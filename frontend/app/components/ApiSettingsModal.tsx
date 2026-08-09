'use client';

import { useState } from 'react';
import { X, Eye, EyeOff, Save } from 'lucide-react';

export default function ApiSettingsModal({ onClose }: { onClose: () => void }) {
  const [keys, setKeys] = useState<Record<string, string>>(() => {
    if (typeof window === 'undefined') return {};
    const saved = localStorage.getItem('apiKeys');
    return saved ? JSON.parse(saved) : {};
  });

  const [showKeys, setShowKeys] = useState<Record<string, boolean>>({});

  const handleChange = (key: string, value: string) => {
    setKeys((prev) => ({ ...prev, [key]: value }));
  };

  const handleSave = () => {
    localStorage.setItem('apiKeys', JSON.stringify(keys));
    alert('API keys saved securely in browser storage');
    onClose();
  };

  const apiKeyFields = [
    { id: 'openai', label: 'OpenAI API Key', placeholder: 'sk-...' },
    { id: 'anthropic', label: 'Anthropic API Key', placeholder: 'sk-ant-...' },
    { id: 'deepseek', label: 'DeepSeek API Key', placeholder: 'sk-...' },
    { id: 'tavily', label: 'Tavily Search API Key', placeholder: 'tvly-...' },
    { id: 'serper', label: 'Serper API Key', placeholder: 'your-key' },
  ];

  return (
    <div className="fixed inset-0 bg-black/50 backdrop-blur flex items-center justify-center z-50">
      <div className="bg-slate-800 border border-slate-700 rounded-xl shadow-2xl max-w-md w-full mx-4">
        {/* Header */}
        <div className="flex justify-between items-center p-6 border-b border-slate-700">
          <h2 className="text-xl font-semibold text-white">API Settings</h2>
          <button
            onClick={onClose}
            className="text-slate-400 hover:text-slate-200 transition"
          >
            <X size={24} />
          </button>
        </div>

        {/* Content */}
        <div className="p-6 space-y-4 max-h-96 overflow-y-auto">
          <p className="text-sm text-slate-400 mb-4">
            Keys are stored securely in your browser&apos;s localStorage and never sent to our servers.
          </p>

          {apiKeyFields.map((field) => (
            <div key={field.id}>
              <label className="block text-sm font-medium text-slate-300 mb-2">
                {field.label}
              </label>
              <div className="flex gap-2">
                <input
                  type={showKeys[field.id] ? 'text' : 'password'}
                  placeholder={field.placeholder}
                  value={keys[field.id] || ''}
                  onChange={(e) => handleChange(field.id, e.target.value)}
                  className="flex-1 px-3 py-2 bg-slate-700 border border-slate-600 rounded-lg text-white placeholder-slate-500 focus:outline-none focus:border-blue-500 text-sm"
                />
                <button
                  onClick={() =>
                    setShowKeys((prev) => ({
                      ...prev,
                      [field.id]: !prev[field.id],
                    }))
                  }
                  className="px-3 py-2 text-slate-400 hover:text-slate-200 transition"
                >
                  {showKeys[field.id] ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </div>
            </div>
          ))}
        </div>

        {/* Footer */}
        <div className="flex gap-3 p-6 border-t border-slate-700">
          <button
            onClick={onClose}
            className="flex-1 px-4 py-2 bg-slate-700 hover:bg-slate-600 text-slate-200 rounded-lg transition font-medium"
          >
            Cancel
          </button>
          <button
            onClick={handleSave}
            className="flex-1 flex items-center justify-center gap-2 px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition font-medium"
          >
            <Save size={18} />
            Save
          </button>
        </div>
      </div>
    </div>
  );
}
