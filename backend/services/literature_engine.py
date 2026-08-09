import asyncio
import httpx
import logging
import re
import xml.etree.ElementTree as ET
from datetime import datetime
from typing import Optional, Dict, Any, List
from pydantic import BaseModel

from backend.config import Settings
from backend.api_config import get_api_config

logger = logging.getLogger(__name__)
settings = Settings()

# Keyword filter used to keep OpenAlex results focused on deep-model /
# deep-learning research specifically, per product requirement.
DEEP_MODEL_KEYWORDS = [
    "deep learning", "deep neural network", "deep model", "convolutional neural network",
    "recurrent neural network", "lstm", "transformer", "attention mechanism",
    "generative adversarial network", "autoencoder", "diffusion model",
    "large language model", "foundation model", "neural architecture search",
    "bert", "gpt", "cnn", "rnn", "gan", "llm",
]
_DEEP_MODEL_PATTERN = re.compile(
    "|".join(re.escape(k) for k in DEEP_MODEL_KEYWORDS), re.IGNORECASE
)

def _is_deep_model_paper(paper: Dict[str, Any]) -> bool:
    text = f"{paper.get('title', '')} {paper.get('abstract', '')}"
    return bool(_DEEP_MODEL_PATTERN.search(text))

# OpenAlex/PubMed/arXiv indexes and relevance ranking are English-centric; a
# full Chinese sentence as the query returns near-zero matches even though
# the underlying corpus does contain Chinese-authored English-language papers.
_CJK_PATTERN = re.compile(r"[一-鿿]")

def contains_cjk(text: str) -> bool:
    return bool(_CJK_PATTERN.search(text))

def extract_year_constraint(topic: str) -> Optional[int]:
    """Extract explicit year constraint from user's topic if present.
    Returns None if no specific year is mentioned, allowing the dynamic
    recent-5-years filter to apply. Examples that would return a year:
    - '2023年深度学习' → 2023
    - 'deep learning papers from 2020' → 2020
    - 'recent work since 2021' → 2021
    """
    year_match = re.search(r'\b(20\d{2})\b', topic)
    if year_match:
        return int(year_match.group(1))
    return None

class ResearchQuery(BaseModel):
    topic: str
    discipline: str
    depth: str = "comprehensive"
    max_papers: int = 50
    # Actual BYOK keys are read from the X-API-Keys header (see research.py);
    # this field is accepted for backward compatibility with older frontend
    # payloads but is not read by the pipeline.
    api_keys: Dict[str, str] = {}

class ResearchResult(BaseModel):
    query: str
    papers: List[Dict[str, Any]]
    summary: str
    generated_code: str
    metadata: Dict[str, Any]

class PrismaLiteratureEngine:
    """PRISMA-compliant literature search across multiple sources"""

    def __init__(self):
        self.timeout = httpx.Timeout(30.0)

    async def search_openalex(
        self, query: str, max_results: int = 50, focus_deep_models: bool = False,
        year_from: Optional[int] = None
    ) -> List[Dict]:
        """Search OpenAlex (free, no auth required).

        When focus_deep_models is set, the query is biased toward deep-learning
        terminology and results are additionally filtered post-hoc so the
        returned set stays on-topic even if OpenAlex's own ranking drifts.

        year_from: if provided, only return papers published >= this year.
        If None, defaults to (current_year - 5) for recency bias."""
        try:
            search_terms = query
            if focus_deep_models:
                search_terms = f"{query} deep learning deep model neural network"

            if year_from is None:
                year_from = datetime.now().year - 5

            current_year = datetime.now().year
            year_to = current_year + 1  # include papers published "this year" in case of clock skew

            async with httpx.AsyncClient(timeout=self.timeout) as client:
                # Over-fetch when filtering client-side, since some results will
                # get dropped by the keyword filter below.
                fetch_count = min(max_results * 3, 100) if focus_deep_models else min(max_results, 100)
                params = {
                    "search": search_terms,
                    "filter": f"publication_year:{year_from}-{year_to}",
                    "per_page": fetch_count,
                    "sort": "publication_date:desc"  # newest first
                }
                resp = await client.get("https://api.openalex.org/works", params=params)
                resp.raise_for_status()
                data = resp.json()
                papers = self._parse_openalex(data.get("results", []))

            if focus_deep_models:
                papers = [p for p in papers if _is_deep_model_paper(p)]

            return papers[:max_results]
        except Exception as e:
            logger.error(f"OpenAlex search error: {e}")
            return []

    async def search_pubmed(
        self, query: str, max_results: int = 50, year_from: Optional[int] = None
    ) -> List[Dict]:
        """Search PubMed (free, no auth required). Two-step NCBI flow: esearch for
        PMIDs, then efetch for the actual article records.

        year_from: if provided, only return papers published >= this year.
        If None, defaults to (current_year - 5) for recency bias."""
        try:
            if year_from is None:
                year_from = datetime.now().year - 5

            async with httpx.AsyncClient(timeout=self.timeout) as client:
                # PubMed date filter syntax: YYYY/MM/DD[PDAT], range: YYYY:YYYY[PDAT]
                date_filter = f" AND {year_from}:3000[PDAT]"
                search_params = {
                    "db": "pubmed",
                    "term": query + date_filter,
                    "retmax": min(max_results, 100),
                    "retmode": "json",
                    "sort": "pub_date",  # newest first
                    "tool": "prisma_agent",
                    "email": "agent@prisma.local"
                }
                search_url = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi"
                resp = await client.get(search_url, params=search_params)
                resp.raise_for_status()
                id_list = resp.json().get("esearchresult", {}).get("idlist", [])

                if not id_list:
                    return []

                fetch_params = {
                    "db": "pubmed",
                    "id": ",".join(id_list),
                    "retmode": "xml",
                    "rettype": "abstract",
                    "tool": "prisma_agent",
                    "email": "agent@prisma.local"
                }
                fetch_url = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi"
                fetch_resp = await client.get(fetch_url, params=fetch_params)
                fetch_resp.raise_for_status()

                return self._parse_pubmed(fetch_resp.text)
        except Exception as e:
            logger.error(f"PubMed search error: {e}")
            return []

    async def search_arxiv(
        self, query: str, max_results: int = 50, year_from: Optional[int] = None
    ) -> List[Dict]:
        """Search arXiv (free, no auth required).

        year_from: if provided, only return papers published >= this year.
        If None, defaults to (current_year - 5) for recency bias.
        arXiv doesn't support server-side date filtering in the API, so we
        fetch extra results and filter client-side."""
        try:
            if year_from is None:
                year_from = datetime.now().year - 5

            async with httpx.AsyncClient(timeout=self.timeout) as client:
                # Over-fetch since we'll filter by year client-side
                fetch_count = min(max_results * 2, 100)
                params = {
                    "search_query": f"all:{query}",
                    "start": 0,
                    "max_results": fetch_count,
                    "sortBy": "submittedDate",
                    "sortOrder": "descending"
                }
                resp = await client.get("https://export.arxiv.org/api/query", params=params)
                resp.raise_for_status()
                papers = self._parse_arxiv(resp.text)

            # Filter by year client-side
            papers = [p for p in papers if p.get("year", 0) >= year_from]
            return papers[:max_results]
        except Exception as e:
            logger.error(f"arXiv search error: {e}")
            return []

    async def search_tavily(self, query: str, api_key: str) -> List[Dict]:
        """Search Tavily (requires BYOK API key)"""
        if not api_key:
            logger.warning("Tavily API key not provided")
            return []

        try:
            async with httpx.AsyncClient(timeout=self.timeout) as client:
                payload = {
                    "api_key": api_key,
                    "query": query,
                    "include_answer": True,
                    "max_results": 10
                }
                resp = await client.post("https://api.tavily.com/search", json=payload)
                resp.raise_for_status()
                data = resp.json()
                return self._parse_tavily(data.get("results", []))
        except Exception as e:
            logger.error(f"Tavily search error: {e}")
            return []

    async def translate_to_english_keywords(self, topic: str, deepseek_key: str) -> str:
        """OpenAlex/PubMed/arXiv search and ranking are English-centric, so a
        Chinese research topic returns near-zero matches even when relevant
        English-language papers exist in the corpus. Use the configured LLM API
        (DeepSeek cloud or local Ollama) to turn the topic into a compact English
        academic search query.

        Falls back to a generic 'deep learning' query if no key is provided,
        rather than sending untranslated Chinese straight to the search APIs."""
        if not deepseek_key:
            logger.warning(
                "Chinese topic with no API key provided; falling back to a "
                "generic English query since literature APIs won't match Chinese text."
            )
            return "deep learning neural network"

        prompt = (
            f"Translate the following research topic into a concise English academic "
            f"search query (3-8 keywords, no punctuation, no explanation) suitable for "
            f"querying OpenAlex/PubMed/arXiv:\n\n{topic}\n\n"
            f"Respond with ONLY the English keywords, nothing else."
        )
        try:
            async with httpx.AsyncClient(timeout=httpx.Timeout(30.0)) as client:
                content = await self._llm_chat(client, deepseek_key, prompt, max_tokens=60)
            translated = content.strip().strip('"').strip()
            return translated or "deep learning neural network"
        except Exception as e:
            logger.error(f"LLM topic translation error: {e}")
            return "deep learning neural network"

    async def _llm_chat(
        self, client: httpx.AsyncClient, user_key: str, prompt: str, max_tokens: int = 4000
    ) -> str:
        """
        Call the configured LLM API (DeepSeek cloud, local Ollama, or custom endpoint).

        Args:
            client: httpx AsyncClient
            user_key: User's API key (from BYOK frontend), overrides env API_KEY if provided
            prompt: The prompt text
            max_tokens: Maximum tokens in response

        Returns:
            The model's response text
        """
        config = get_api_config()
        api_key = user_key if user_key else config["api_key"]
        base_url = config["base_url"]
        model = config["model"]

        # Interceptor: a user-supplied key of exactly "ollama" (case-insensitive)
        # routes this call to a local Ollama instance instead of the configured
        # cloud endpoint, regardless of API_BASE_URL/MODEL_NAME env settings.
        if user_key and user_key.strip().lower() == "ollama":
            base_url = "http://localhost:11434/v1"
            api_key = "ollama"
            model = "qwen2.5-coder:7b"

        resp = await client.post(
            f"{base_url}/chat/completions",
            headers={
                "Authorization": f"Bearer {api_key}",
                "Content-Type": "application/json"
            },
            json={
                "model": model,
                "messages": [{"role": "user", "content": prompt}],
                "temperature": 0.3,
                "max_tokens": max_tokens
            }
        )
        resp.raise_for_status()
        data = resp.json()
        return data["choices"][0]["message"]["content"]

    async def _extract_batch_insights(
        self, client: httpx.AsyncClient, user_key: str, topic: str, batch: List[Dict],
        batch_index: int, use_chinese: bool = False
    ) -> str:
        """Map step: ask the configured LLM to extract method/architecture/application
        for one batch of papers, so every paper actually gets read by the model
        instead of being truncated out of a single oversized prompt."""
        digest = "\n\n".join(
            f"[{i}] Title: {p.get('title', '(untitled)')}\n"
            f"Year: {p.get('year', 'n/a')} | Source: {p.get('source', '')}\n"
            f"Abstract: {(p.get('abstract') or '(no abstract available)')[:800]}"
            for i, p in enumerate(batch, start=1)
        )

        if use_chinese:
            prompt = (
                f"你正在为主题「{topic}」撰写深度学习模型的文献综述。对于以下 {len(batch)} 篇论文，"
                f"请逐篇提取：\n"
                f"- 核心方法/模型架构（例如 Transformer 变体、CNN、GAN、扩散模型、混合方法）\n"
                f"- 应用场景/目标任务\n"
                f"- 一个关键技术洞察或贡献\n\n"
                f"论文：\n{digest}\n\n"
                f"请用中文回复，每篇论文用编号 [1]..[{len(batch)}] 标识为一个结构化要点块。"
                f"务必具体且技术性强，不要只是重述标题。"
            )
        else:
            prompt = (
                f"You are analyzing academic papers on deep learning models for a literature "
                f"review on '{topic}'. For EACH of the {len(batch)} papers below, extract:\n"
                f"- Core method / model architecture used (e.g. Transformer variant, CNN, GAN, "
                f"diffusion model, hybrid approach)\n"
                f"- Application scenario / task it targets\n"
                f"- One key technical insight or contribution\n\n"
                f"Papers:\n{digest}\n\n"
                f"Respond with one structured bullet block per paper, numbered [1]..[{len(batch)}]. "
                f"Be specific and technical; do not just restate the title."
            )
        try:
            return await self._llm_chat(client, user_key, prompt, max_tokens=2500)
        except Exception as e:
            logger.error(f"LLM batch extraction error (batch {batch_index}): {e}")
            raise

    async def generate_analysis(
        self, topic: str, discipline: str, papers: List[Dict], deepseek_key: str
    ) -> Dict[str, str]:
        """Real map-reduce deep analysis over the full paper set using the configured LLM:

        1. Map: split papers into batches and extract method/architecture/application
           per paper (so all papers get genuinely read by the model, not just the
           first N that fit in one prompt).
        2. Reduce: synthesize the per-batch extractions into a cross-paper comparison
           of technical routes, insights, and trends.

        When topic contains Chinese, outputs the synthesis in Chinese too.

        Raises if a key is present but any LLM call fails, so callers surface
        the real error instead of silently writing a placeholder report."""
        if not deepseek_key:
            return {
                "summary": (
                    f"No API key was provided, so no LLM synthesis was run. "
                    f"{len(papers)} papers on '{topic}' ({discipline}) were retrieved; "
                    f"see papers.json for the raw records."
                ),
                "generated_code": ""
            }

        if not papers:
            return {
                "summary": f"No papers were retrieved for '{topic}' ({discipline}); nothing to analyze.",
                "generated_code": ""
            }

        use_chinese = contains_cjk(topic)
        batch_size = 8
        batches = [papers[i:i + batch_size] for i in range(0, len(papers), batch_size)]
        # Cap concurrent LLM calls so a 50-paper run doesn't fire 7 requests
        # at once and trip provider rate limits.
        semaphore = asyncio.Semaphore(3)

        async def _bounded_extract(batch, idx):
            async with semaphore:
                return await self._extract_batch_insights(
                    client, deepseek_key, topic, batch, idx, use_chinese=use_chinese
                )

        async with httpx.AsyncClient(timeout=httpx.Timeout(180.0)) as client:
            try:
                batch_insights = await asyncio.gather(*[
                    _bounded_extract(batch, idx) for idx, batch in enumerate(batches)
                ])
            except Exception as e:
                logger.error(f"LLM map-phase error: {e}")
                raise

            combined_insights = "\n\n".join(
                f"--- Batch {i + 1} (papers {i * batch_size + 1}-{i * batch_size + len(batches[i])}) ---\n{ins}"
                for i, ins in enumerate(batch_insights)
            )

            if use_chinese:
                synthesis_prompt = (
                    f"你之前对 {len(papers)} 篇深度学习模型论文进行了逐篇提取（主题：「{topic}」，"
                    f"学科：{discipline}），以下是提取的笔记：\n\n{combined_insights}\n\n"
                    f"现在请撰写一篇深入、技术性强的 PRISMA 风格综述，包含以下章节：\n"
                    f"## 技术路线对比\n"
                    f"按模型架构家族（例如基于 Transformer、基于 CNN、GAN/扩散模型、混合方法）对论文分组，"
                    f"并比较它们的权衡取舍。\n"
                    f"## 跨论文洞察\n"
                    f"识别跨论文的趋同发现、矛盾之处和研究空白。\n"
                    f"## 应用场景全景\n"
                    f"总结哪些应用领域占主导，以及方法如何映射到这些领域。\n"
                    f"## 趋势总结\n"
                    f"基于可见的发表年份和架构演进，描述该领域的发展轨迹。\n\n"
                    f"请用 Markdown 格式撰写，具体且引用论文编号/标题。"
                    f"综述之后，添加精确的分隔符 '###CODE###'，然后附上一个简短的 Python 脚本"
                    f"（使用 pandas/matplotlib），用于分析该论文集的发表年份和来源分布，"
                    f"假设同目录下有相同记录的 papers.json 文件。"
                )
            else:
                synthesis_prompt = (
                    f"You previously extracted per-paper method/architecture/application notes for "
                    f"{len(papers)} papers on deep learning models, for a literature review on "
                    f"'{topic}' ({discipline}). Here are those extraction notes:\n\n{combined_insights}\n\n"
                    f"Now write a deep, technical PRISMA-style synthesis with these sections:\n"
                    f"## Technical Route Comparison\n"
                    f"Group the papers by model architecture family (e.g. Transformer-based, "
                    f"CNN-based, GAN/diffusion-based, hybrid) and compare their tradeoffs.\n"
                    f"## Cross-Paper Insights\n"
                    f"Identify convergent findings, contradictions, and gaps across papers.\n"
                    f"## Application Landscape\n"
                    f"Summarize which application domains dominate and how methods map to them.\n"
                    f"## Trend Summary\n"
                    f"Describe the trajectory of the field based on publication years and "
                    f"architecture evolution visible in this set.\n\n"
                    f"Write in Markdown. Be specific and cite paper numbers/titles where relevant. "
                    f"After the synthesis, add the exact marker line '###CODE###' followed by a short "
                    f"Python script (pandas/matplotlib) that analyzes publication-year and source "
                    f"distribution for this paper set, assuming a papers.json file with the same "
                    f"records in the same directory."
                )

            try:
                content = await self._llm_chat(client, deepseek_key, synthesis_prompt, max_tokens=4000)
            except Exception as e:
                logger.error(f"LLM reduce-phase error: {e}")
                raise

        if "###CODE###" in content:
            summary, code = content.split("###CODE###", 1)
        else:
            summary, code = content, ""

        return {"summary": summary.strip(), "generated_code": code.strip()}

    def _parse_openalex(self, results: List[Dict]) -> List[Dict]:
        """Parse OpenAlex results"""
        papers = []
        for result in results:
            papers.append({
                "title": result.get("title", ""),
                "authors": [a["author"]["display_name"] for a in result.get("authorships", [])[:5]],
                "year": result.get("publication_year", 0),
                "citations": result.get("cited_by_count", 0),
                "doi": result.get("doi", ""),
                "url": result.get("landing_page_url", ""),
                "abstract": result.get("abstract", ""),
                "source": "OpenAlex"
            })
        return papers

    def _parse_pubmed(self, xml_text: str) -> List[Dict]:
        """Parse a PubMed efetch PubmedArticleSet XML response"""
        papers = []
        try:
            root = ET.fromstring(xml_text)
            for article in root.findall(".//PubmedArticle"):
                title_el = article.find(".//ArticleTitle")
                title = title_el.text if title_el is not None and title_el.text else ""

                abstract = " ".join(
                    t.text for t in article.findall(".//AbstractText") if t.text
                ).strip()

                authors = []
                for author in article.findall(".//AuthorList/Author"):
                    last = author.findtext("LastName", default="")
                    fore = author.findtext("ForeName", default="")
                    name = f"{fore} {last}".strip()
                    if name:
                        authors.append(name)

                year_el = article.find(".//PubDate/Year")
                year = int(year_el.text) if year_el is not None and year_el.text and year_el.text.isdigit() else 0

                doi = ""
                for aid in article.findall(".//ArticleId"):
                    if aid.get("IdType") == "doi" and aid.text:
                        doi = aid.text
                        break

                pmid_el = article.find(".//PMID")
                pmid = pmid_el.text if pmid_el is not None else ""
                url = f"https://pubmed.ncbi.nlm.nih.gov/{pmid}/" if pmid else ""

                papers.append({
                    "title": title,
                    "authors": authors[:5],
                    "year": year,
                    "citations": 0,
                    "doi": doi,
                    "url": url,
                    "abstract": abstract,
                    "source": "PubMed"
                })
        except ET.ParseError as e:
            logger.error(f"PubMed XML parse error: {e}")
        return papers

    def _parse_arxiv(self, xml_text: str) -> List[Dict]:
        """Parse an arXiv Atom feed response"""
        papers = []
        ns = {"atom": "http://www.w3.org/2005/Atom"}
        try:
            root = ET.fromstring(xml_text)
            for entry in root.findall("atom:entry", ns):
                title = (entry.findtext("atom:title", default="", namespaces=ns) or "").strip().replace("\n", " ")
                summary = (entry.findtext("atom:summary", default="", namespaces=ns) or "").strip().replace("\n", " ")
                published = entry.findtext("atom:published", default="", namespaces=ns) or ""
                year = int(published[:4]) if published[:4].isdigit() else 0
                authors = [
                    (a.findtext("atom:name", default="", namespaces=ns) or "").strip()
                    for a in entry.findall("atom:author", ns)
                ]
                url = entry.findtext("atom:id", default="", namespaces=ns) or ""

                papers.append({
                    "title": title,
                    "authors": [a for a in authors if a],
                    "year": year,
                    "citations": 0,
                    "doi": "",
                    "url": url,
                    "abstract": summary,
                    "source": "arXiv"
                })
        except ET.ParseError as e:
            logger.error(f"arXiv XML parse error: {e}")
        return papers

    def _parse_tavily(self, results: List[Dict]) -> List[Dict]:
        """Parse Tavily results"""
        papers = []
        for result in results:
            papers.append({
                "title": result.get("title", ""),
                "authors": [],
                "year": 0,
                "citations": 0,
                "doi": "",
                "url": result.get("url", ""),
                "abstract": result.get("content", ""),
                "source": "Tavily"
            })
        return papers

engine = PrismaLiteratureEngine()
