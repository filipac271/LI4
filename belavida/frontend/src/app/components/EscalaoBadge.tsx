import React from 'react';

const ESCALAO_CORES: Record<string, string> = {
  'Infantis':  'bg-purple-100 text-purple-800',
  'Iniciados': 'bg-blue-100 text-blue-800',
  'Juvenis':   'bg-cyan-100 text-cyan-800',
  'Juniores':  'bg-orange-100 text-orange-800',
  'Seniores':  'bg-emerald-100 text-emerald-800',
};

const FALLBACK_CORES = [
  'bg-pink-100 text-pink-800',
  'bg-indigo-100 text-indigo-800',
  'bg-amber-100 text-amber-800',
  'bg-teal-100 text-teal-800',
  'bg-rose-100 text-rose-800',
];

function escalaoClasses(nome: string): string {
  if (ESCALAO_CORES[nome]) return ESCALAO_CORES[nome];
  const idx = nome.split('').reduce((acc, c) => acc + c.charCodeAt(0), 0) % FALLBACK_CORES.length;
  return FALLBACK_CORES[idx];
}

export const EscalaoBadge = ({ nome }: { nome: string }) => (
  <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${escalaoClasses(nome)}`}>
    {nome}
  </span>
);
