'use client';

import { useEffect, useRef } from 'react';
import { AlertCircle, CheckCircle, Clock } from 'lucide-react';

export default function ResearchLogs({ logs }: { logs: string[] }) {
  const scrollRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (scrollRef.current) {
      scrollRef.current.scrollTop = scrollRef.current.scrollHeight;
    }
  }, [logs]);

  const getLogIcon = (log: string) => {
    if (log.includes('error') || log.includes('Error')) return <AlertCircle size={16} className="text-red-400" />;
    if (log.includes('completed') || log.includes('Complete')) return <CheckCircle size={16} className="text-green-400" />;
    return <Clock size={16} className="text-blue-400" />;
  };

  return (
    <div className="bg-slate-800 border border-slate-700 rounded-xl p-6 shadow-xl">
      <h3 className="text-lg font-semibold text-white mb-4">Agent Logs</h3>
      <div
        ref={scrollRef}
        className="bg-slate-900 rounded-lg p-4 h-96 overflow-y-auto font-mono text-sm space-y-2"
      >
        {logs.length === 0 ? (
          <p className="text-slate-500">Waiting for agent output...</p>
        ) : (
          logs.map((log, idx) => (
            <div key={idx} className="flex gap-3 text-slate-300">
              <span className="text-slate-600 flex-shrink-0">[{idx + 1}]</span>
              <span className="flex-shrink-0">{getLogIcon(log)}</span>
              <span className="break-words flex-1">{log}</span>
            </div>
          ))
        )}
      </div>
    </div>
  );
}
