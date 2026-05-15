import React from 'react';
import { Navigate } from 'react-router';
import { useAppContext } from '../store';
import { Button, Badge } from '../components/ui';
import { Mail, CheckCircle, Search, ChevronDown, ChevronRight } from 'lucide-react';
import { Input } from '../components/ui';
import { api } from '../../lib/api';

interface Quota {
  id: string;
  atleta: {
    id: string;
    nome: string;
    nif: string;
  };
  periodo: string;
  valor: number;
  estado: string;
}

interface AtletaGroup {
  atleta: Quota['atleta'];
  quotas: Quota[];
}

function estadoBadge(estado: string) {
  if (estado === 'atraso') return <Badge variant="danger">Em atraso</Badge>;
  if (estado === 'pendente') return <Badge variant="warning">Pendente</Badge>;
  return <Badge variant="success">Paga</Badge>;
}

export const BillingPage = () => {
  const { user } = useAppContext();
  const [searchTerm, setSearchTerm] = React.useState('');
  const [quotas, setQuotas] = React.useState<Quota[]>([]);
  const [loading, setLoading] = React.useState(true);
  const [expanded, setExpanded] = React.useState<Set<string>>(new Set());

  if (user?.perfil === 'treinador') {
    return <Navigate to="/dashboard" replace />;
  }

  React.useEffect(() => {
    const carregar = async () => {
      try {
        setLoading(true);
        const data = await api.get('/api/quotas/pendentes');
        setQuotas(data);
      } catch (err) {
        console.error('Erro ao carregar quotas:', err);
      } finally {
        setLoading(false);
      }
    };
    carregar();
  }, []);

  const groupByAtleta = (list: Quota[]): AtletaGroup[] => {
    const map = new Map<string, AtletaGroup>();
    for (const q of list) {
      if (!map.has(q.atleta.id)) {
        map.set(q.atleta.id, { atleta: q.atleta, quotas: [] });
      }
      map.get(q.atleta.id)!.quotas.push(q);
    }
    return Array.from(map.values());
  };

  const marcarPaga = async (id: string) => {
    if (window.confirm('Confirmar o pagamento manual desta mensalidade?')) {
      try {
        await api.post('/api/quotas/pagar', { idQuota: id });
        setQuotas(prev => prev.filter(q => q.id !== id));
      } catch (err: any) {
        alert(err.message || 'Erro ao marcar quota como paga.');
      }
    }
  };

  const enviarEmail = async (id: string) => {
    try {
      await api.post(`/api/quotas/${id}/notificar`, {});
      alert('Notificação registada com sucesso!');
    } catch (err: any) {
      alert(err.message || 'Erro ao enviar notificação.');
    }
  };

  const toggleExpanded = (atletaId: string) => {
    setExpanded(prev => {
      const next = new Set<string>(prev);
      if (next.has(atletaId)) next.delete(atletaId);
      else next.add(atletaId);
      return next;
    });
  };

  const filtered = groupByAtleta(
    quotas.filter(q =>
      q.atleta?.nome.toLowerCase().includes(searchTerm.toLowerCase()) ||
      q.atleta?.nif.includes(searchTerm)
    )
  );

  return (
    <div className="max-w-6xl mx-auto space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Mensalidades</h1>
        <p className="text-sm text-slate-500">Consulte o histórico e efetue a cobrança de mensalidades aos atletas ativos.</p>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-slate-200">
        <div className="p-4 border-b border-slate-100">
          <div className="relative w-full md:w-96">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-slate-400" />
            <Input
              placeholder="Pesquisar por Atleta..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="pl-10"
            />
          </div>
        </div>

        {loading ? (
          <div className="px-6 py-8 text-center text-slate-500">A carregar mensalidades...</div>
        ) : filtered.length === 0 ? (
          <div className="px-6 py-8 text-center text-slate-500">Nenhuma mensalidade pendente encontrada.</div>
        ) : (
          <div className="divide-y divide-slate-100">
            {filtered.map(({ atleta, quotas: qs }) => {
              const isOpen = expanded.has(atleta.id);
              const nAtraso = qs.filter(q => q.estado === 'atraso').length;
              const nPendente = qs.filter(q => q.estado === 'pendente').length;

              return (
                <div key={atleta.id}>
                  {/* Athlete header row */}
                  <button
                    type="button"
                    onClick={() => toggleExpanded(atleta.id)}
                    className="w-full flex items-center gap-4 px-6 py-4 hover:bg-slate-50 text-left"
                  >
                    <span className="text-slate-400">
                      {isOpen ? <ChevronDown className="h-4 w-4" /> : <ChevronRight className="h-4 w-4" />}
                    </span>
                    <div className="flex-1 min-w-0">
                      <p className="font-semibold text-slate-900">{atleta.nome}</p>
                      <p className="text-xs text-slate-500">NIF: {atleta.nif}</p>
                    </div>
                    <div className="flex items-center gap-2 flex-shrink-0">
                      {nAtraso > 0 && (
                        <Badge variant="danger">{nAtraso} em atraso</Badge>
                      )}
                      {nPendente > 0 && (
                        <Badge variant="warning">{nPendente} pendente{nPendente > 1 ? 's' : ''}</Badge>
                      )}
                    </div>
                  </button>

                  {/* Expanded months */}
                  {isOpen && (
                    <div className="bg-slate-50 border-t border-slate-100">
                      <table className="w-full text-left text-sm">
                        <thead>
                          <tr className="text-slate-400 text-xs">
                            <th className="pl-14 pr-4 py-2 font-medium">Período</th>
                            <th className="px-4 py-2 font-medium">Estado</th>
                            <th className="px-4 py-2 font-medium text-right">Ações</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-slate-100">
                          {qs.map(quota => (
                            <tr key={quota.id} className="hover:bg-white">
                              <td className="pl-14 pr-4 py-3 font-medium text-slate-800">
                                {quota.periodo}
                              </td>
                              <td className="px-4 py-3">
                                {estadoBadge(quota.estado)}
                              </td>
                              <td className="px-4 py-3 text-right space-x-2">
                                <Button
                                  variant="secondary"
                                  size="sm"
                                  onClick={() => enviarEmail(quota.id)}
                                  className="text-blue-600 hover:bg-blue-50 border-blue-200"
                                >
                                  <Mail className="h-4 w-4 mr-1" /> Cobrar (Email)
                                </Button>
                                <Button
                                  size="sm"
                                  onClick={() => marcarPaga(quota.id)}
                                  className="bg-emerald-600 hover:bg-emerald-700"
                                >
                                  <CheckCircle className="h-4 w-4 mr-1" /> Marcar Paga
                                </Button>
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  )}
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
};