import React from 'react';
import { useNavigate } from 'react-router';
import { useAppContext } from '../store';
import { Button, Input, Badge } from '../components/ui';
import { Search, Plus, Edit2, ArchiveX } from 'lucide-react';
import { api } from '../../lib/api';
import { EscalaoBadge } from '../components/EscalaoBadge';

export interface Atleta {
  id: string;
  nome: string;
  dataNascimento: string;
  cc: string;
  nif: string;
  email: string;
  contactoEmergencia: string;
  dadosMedicos: string;
  ativo: boolean;
  escalao?: { id: string; nome: string };
}

export const AthletesPage = () => {
  const { user } = useAppContext();
  const navigate = useNavigate();
  const [searchTerm, setSearchTerm] = React.useState('');
  const [filter, setFilter] = React.useState<'active' | 'inactive'>('active');
  const [atletas, setAtletas] = React.useState<Atleta[]>([]);
  const [loading, setLoading] = React.useState(true);

  React.useEffect(() => {
    let cancelled = false;
    const carregar = async () => {
      try {
        setLoading(true);
        const endpoint = filter === 'active' ? '/api/atletas' : '/api/atletas/inativos';
        const data = await api.get(endpoint);
        if (!cancelled) setAtletas(data);
      } catch (err) {
        if (!cancelled) console.error('Erro ao carregar atletas:', err);
      } finally {
        if (!cancelled) setLoading(false);
      }
    };
    carregar();
    return () => { cancelled = true; };
  }, [filter]);

  const desativar = async (id: string, nome: string) => {
    if (window.confirm(`Desativar o atleta ${nome}? Isto irá removê-lo das listas operacionais.`)) {
      try {
        await api.delete(`/api/atletas/${id}`);
        setAtletas(atletas.filter(a => a.id !== id));
      } catch (err) {
        console.error('Erro ao desativar atleta:', err);
      }
    }
  };

  const filteredAtletas = atletas.filter(a => {
    return a.nome.toLowerCase().includes(searchTerm.toLowerCase()) || 
           a.nif.includes(searchTerm);
  });

  return (
    <div className="max-w-6xl mx-auto space-y-6">
      <div className="flex flex-col md:flex-row justify-between items-start md:items-center gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Atletas</h1>
          <p className="text-sm text-slate-500">Gestão de fichas de atletas do clube.</p>
        </div>
        {user?.perfil !== 'treinador' && (
          <Button onClick={() => navigate('/dashboard/athletes/new')} className="flex items-center space-x-2">
            <Plus className="h-4 w-4" />
            <span>Novo Atleta</span>
          </Button>
        )}
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-slate-200">
        <div className="p-4 border-b border-slate-100 flex flex-col md:flex-row justify-between gap-4 items-center">
          <div className="relative w-full md:w-96">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-slate-400" />
            <Input
              placeholder="Pesquisar por Nome ou NIF..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="pl-10"
            />
          </div>
          <div className="flex rounded-md p-1 bg-slate-100">
            <button
              onClick={() => setFilter('active')}
              className={`px-4 py-1.5 text-sm font-medium rounded-sm transition-colors ${filter === 'active' ? 'bg-white shadow-sm text-slate-900' : 'text-slate-500 hover:text-slate-700'}`}
            >
              Ativos
            </button>
            <button
              onClick={() => setFilter('inactive')}
              className={`px-4 py-1.5 text-sm font-medium rounded-sm transition-colors ${filter === 'inactive' ? 'bg-white shadow-sm text-slate-900' : 'text-slate-500 hover:text-slate-700'}`}
            >
              Inativos (Histórico)
            </button>
          </div>
        </div>

        <div className="overflow-x-auto">
          {loading ? (
            <div className="px-6 py-8 text-center text-slate-500">A carregar atletas...</div>
          ) : (
            <table className="w-full text-left text-sm whitespace-nowrap">
              <thead className="bg-slate-50 text-slate-500">
                <tr>
                  <th className="px-6 py-3 font-medium">Nome</th>
                  <th className="px-6 py-3 font-medium">Escalão</th>
                  <th className="px-6 py-3 font-medium">NIF</th>
                  <th className="px-6 py-3 font-medium">Estado</th>
                  <th className="px-6 py-3 font-medium text-right">Ações</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filteredAtletas.map(a => (
                  <tr key={a.id} className="hover:bg-slate-50">
                    <td className="px-6 py-4 font-medium text-slate-800">{a.nome}</td>
                    <td className="px-6 py-4">
                      {a.escalao ? <EscalaoBadge nome={a.escalao.nome} /> : <span className="text-slate-300">—</span>}
                    </td>
                    <td className="px-6 py-4 text-slate-500">{a.nif}</td>
                    <td className="px-6 py-4">
                      <Badge variant={a.ativo ? 'success' : 'default'}>
                        {a.ativo ? 'Ativo' : 'Inativo'}
                      </Badge>
                    </td>
                    <td className="px-6 py-4 text-right space-x-2">
                      {a.ativo && (
                        <Button variant="secondary" size="sm" onClick={() => navigate(`/dashboard/athletes/${a.id}`)}>
                          <Edit2 className="h-3.5 w-3.5 mr-1" /> Editar
                        </Button>
                      )}
                      {a.ativo && user?.perfil !== 'treinador' && (
                        <Button
                          variant="ghost"
                          size="sm"
                          className="text-red-600 hover:text-red-700 hover:bg-red-50"
                          onClick={() => desativar(a.id, a.nome)}
                        >
                          <ArchiveX className="h-3.5 w-3.5" />
                        </Button>
                      )}
                    </td>
                  </tr>
                ))}
                {filteredAtletas.length === 0 && (
                  <tr>
                    <td colSpan={5} className="px-6 py-8 text-center text-slate-500">
                      Nenhum atleta encontrado.
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          )}
        </div>
      </div>
    </div>
  );
};