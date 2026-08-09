'use client';

import { Download, Package } from 'lucide-react';
import ReactMarkdown from 'react-markdown';
import remarkGfm from 'remark-gfm';

interface ResearchResults {
  total_papers?: number;
  summary?: string;
  sources?: {
    openalex?: number;
    pubmed?: number;
    arxiv?: number;
    tavily?: number;
  };
}

export default function ResultsRenderer({ results, taskId }: { results: ResearchResults; taskId: string }) {
  const handleDownload = async () => {
    try {
      const response = await fetch(`/api/files/download/${taskId}`);

      if (!response.ok) {
        const body = await response.json().catch(() => null);
        throw new Error(body?.detail || `HTTP ${response.status}`);
      }

      const blob = await response.blob();
      const url = window.URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `research_results_${taskId}.zip`;
      a.click();
      window.URL.revokeObjectURL(url);
    } catch (error) {
      console.error('Download error:', error);
      alert(error instanceof Error ? error.message : 'Failed to download results');
    }
  };

  return (
    <div className="bg-slate-800 border border-slate-700 rounded-xl p-6 shadow-xl">
      <h3 className="text-lg font-semibold text-white mb-4 flex items-center gap-2">
        <Package size={20} className="text-green-400" />
        Research Results
      </h3>

      <div className="space-y-4 mb-6">
        <div className="grid grid-cols-2 gap-4">
          <div className="p-4 bg-slate-700/50 rounded-lg">
            <p className="text-xs text-slate-400 mb-1">Total Papers</p>
            <p className="text-2xl font-bold text-white">{results?.total_papers || 0}</p>
          </div>
          {results?.sources && (
            <>
              <div className="p-4 bg-slate-700/50 rounded-lg">
                <p className="text-xs text-slate-400 mb-1">OpenAlex</p>
                <p className="text-lg font-semibold text-blue-400">{results.sources.openalex}</p>
              </div>
              <div className="p-4 bg-slate-700/50 rounded-lg">
                <p className="text-xs text-slate-400 mb-1">PubMed</p>
                <p className="text-lg font-semibold text-green-400">{results.sources.pubmed}</p>
              </div>
              <div className="p-4 bg-slate-700/50 rounded-lg">
                <p className="text-xs text-slate-400 mb-1">arXiv</p>
                <p className="text-lg font-semibold text-cyan-400">{results.sources.arxiv}</p>
              </div>
            </>
          )}
        </div>

        <button
          onClick={handleDownload}
          className="w-full flex items-center justify-center gap-2 px-4 py-3 bg-gradient-to-r from-green-500 to-emerald-500 hover:from-green-600 hover:to-emerald-600 text-white font-semibold rounded-lg transition"
        >
          <Download size={20} />
          Download Results (ZIP)
        </button>
      </div>

      {results?.summary && (
        <div>
          <h4 className="text-sm font-semibold text-slate-300 mb-2">Literature Review Summary</h4>
          <div className="bg-slate-900 rounded-lg p-4 max-h-[32rem] overflow-y-auto text-sm text-slate-200 [&_h2]:text-base [&_h2]:font-semibold [&_h2]:text-blue-400 [&_h2]:mt-4 [&_h2]:mb-2 [&_p]:mb-2 [&_ul]:list-disc [&_ul]:pl-5 [&_li]:mb-1">
            <ReactMarkdown remarkPlugins={[remarkGfm]}>{results.summary}</ReactMarkdown>
          </div>
        </div>
      )}
    </div>
  );
}
