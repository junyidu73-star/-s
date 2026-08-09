'use client';

import { useState, useEffect } from 'react';
import { Settings, Play, Loader } from 'lucide-react';
import ApiSettingsModal from './components/ApiSettingsModal';
import ResearchLogs from './components/ResearchLogs';
import ResultsRenderer from './components/ResultsRenderer';

export default function Home() {
  const [topic, setTopic] = useState('');
  const [discipline, setDiscipline] = useState('');
  const [isRunning, setIsRunning] = useState(false);
  const [showSettings, setShowSettings] = useState(false);
  const [logs, setLogs] = useState<string[]>([]);
  const [results, setResults] = useState(null);
  const [taskId, setTaskId] = useState('');

  const apiUrl = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000/api';

  useEffect(() => {
    if (!taskId) return;

    const wsBase = apiUrl.replace('/api', '').replace(/^http/, 'ws');
    const ws = new WebSocket(`${wsBase}/ws/agent-logs`);

    ws.onmessage = (event) => {
      try {
        const data = JSON.parse(event.data);
        setLogs((prev) => [...prev, data.message || JSON.stringify(data)]);

        if (data.status === 'completed') {
          setResults(data.results);
          setIsRunning(false);
        } else if (data.status === 'error') {
          setIsRunning(false);
        }
      } catch {
        setLogs((prev) => [...prev, event.data]);
      }
    };

    ws.onerror = (error) => {
      console.error('WebSocket error:', error);
      setLogs((prev) => [...prev, 'Connection error']);
    };

    return () => ws.close();
  }, [taskId, apiUrl]);

  const handleStartResearch = async () => {
    if (!topic || !discipline) {
      alert('Please enter topic and discipline');
      return;
    }

    const apiKeys = localStorage.getItem('apiKeys') || '{}';

    try {
      setIsRunning(true);
      setLogs([]);
      setResults(null);

      const response = await fetch(`${apiUrl}/research/start`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-API-Keys': apiKeys,
        },
        body: JSON.stringify({
          topic,
          discipline,
          depth: 'comprehensive',
          max_papers: 50,
          api_keys: JSON.parse(apiKeys),
        }),
      });

      if (!response.ok) {
        const errorText = await response.text();
        throw new Error(`HTTP ${response.status}: ${errorText}`);
      }

      const data = await response.json();
      if (!data.task_id) {
        throw new Error('No task ID in response');
      }

      setTaskId(data.task_id);
      setLogs([data.message || 'Research started...']);
    } catch (error) {
      console.error('Error:', error);
      setLogs([`Error: ${error instanceof Error ? error.message : 'Failed to start research'}`]);
      setIsRunning(false);
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-900 via-slate-800 to-slate-900">
      {/* Header */}
      <header className="sticky top-0 z-50 border-b border-slate-700 bg-slate-900/95 backdrop-blur">
        <div className="max-w-7xl mx-auto px-6 py-4 flex justify-between items-center">
          <div>
            <h1 className="text-3xl font-bold bg-gradient-to-r from-blue-400 to-cyan-400 bg-clip-text text-transparent">
              PRISMA Deep Research Agent
            </h1>
            <p className="text-slate-400 text-sm mt-1">Automated literature review with BYOK API management</p>
          </div>
          <button
            onClick={() => setShowSettings(true)}
            className="flex items-center gap-2 px-4 py-2 bg-slate-700 hover:bg-slate-600 rounded-lg text-slate-200 transition"
          >
            <Settings size={20} />
            API Settings
          </button>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-6 py-8">
        {/* Input Section */}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-8 mb-8">
          <div className="lg:col-span-2">
            <div className="bg-slate-800 border border-slate-700 rounded-xl p-6 shadow-xl">
              <h2 className="text-xl font-semibold text-white mb-4">Research Query</h2>

              <div className="space-y-4 mb-6">
                <div>
                  <label className="block text-sm font-medium text-slate-300 mb-2">Research Topic</label>
                  <input
                    type="text"
                    placeholder="e.g., Machine Learning in Healthcare"
                    value={topic}
                    onChange={(e) => setTopic(e.target.value)}
                    disabled={isRunning}
                    className="w-full px-4 py-3 bg-slate-700 border border-slate-600 rounded-lg text-white placeholder-slate-400 focus:outline-none focus:border-blue-500 disabled:opacity-50"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium text-slate-300 mb-2">Discipline</label>
                  <select
                    value={discipline}
                    onChange={(e) => setDiscipline(e.target.value)}
                    disabled={isRunning}
                    className="w-full px-4 py-3 bg-slate-700 border border-slate-600 rounded-lg text-white focus:outline-none focus:border-blue-500 disabled:opacity-50"
                  >
                    <option value="">Select a discipline...</option>
                    <option value="Computer Science">Computer Science</option>
                    <option value="Biomedical">Biomedical</option>
                    <option value="Physics">Physics</option>
                    <option value="Chemistry">Chemistry</option>
                    <option value="Engineering">Engineering</option>
                    <option value="Mathematics">Mathematics</option>
                    <option value="Medicine">Medicine</option>
                    <option value="Other">Other</option>
                  </select>
                </div>
              </div>

              <button
                onClick={handleStartResearch}
                disabled={isRunning || !topic || !discipline}
                className="w-full flex items-center justify-center gap-2 px-6 py-3 bg-gradient-to-r from-blue-500 to-cyan-500 hover:from-blue-600 hover:to-cyan-600 text-white font-semibold rounded-lg transition disabled:opacity-50 disabled:cursor-not-allowed"
              >
                {isRunning ? (
                  <>
                    <Loader size={20} className="animate-spin" />
                    Researching...
                  </>
                ) : (
                  <>
                    <Play size={20} />
                    Start Research
                  </>
                )}
              </button>
            </div>
          </div>

          {/* Quick Stats */}
          <div className="bg-slate-800 border border-slate-700 rounded-xl p-6 shadow-xl">
            <h3 className="text-lg font-semibold text-white mb-4">Status</h3>
            <div className="space-y-3">
              <div className="p-3 bg-slate-700/50 rounded-lg">
                <p className="text-xs text-slate-400 mb-1">Task ID</p>
                <p className="text-sm font-mono text-blue-400">{taskId || 'None'}</p>
              </div>
              <div className="p-3 bg-slate-700/50 rounded-lg">
                <p className="text-xs text-slate-400 mb-1">Status</p>
                <p className="text-sm text-slate-300">{isRunning ? 'Running' : 'Ready'}</p>
              </div>
              <div className="p-3 bg-slate-700/50 rounded-lg">
                <p className="text-xs text-slate-400 mb-1">Logs</p>
                <p className="text-sm text-slate-300">{logs.length} messages</p>
              </div>
            </div>
          </div>
        </div>

        {/* Logs and Results */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
          <ResearchLogs logs={logs} />
          {results && <ResultsRenderer results={results} taskId={taskId} />}
        </div>
      </main>

      {/* API Settings Modal */}
      {showSettings && <ApiSettingsModal onClose={() => setShowSettings(false)} />}
    </div>
  );
}
