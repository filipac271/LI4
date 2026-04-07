import React from 'react';
import { Navigate } from 'react-router';
import { useAppContext } from '../store';
import { Button, Badge } from '../components/ui';
import { Mail, CheckCircle, Search } from 'lucide-react';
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

export const BillingPage = () => {
  const { user } = useAppContext();
  const [searchTerm, setSearchTerm] = React.useState('');
  const [quotas, setQuotas] = React.useState<Quota[]>([]);
  const [loading, setLoading] = React.useState(true);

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

  const marcarPaga = async (id: string) => {
    if (window.confirm('Confirmar o pagamento manual desta mensalidade?')) {
      try {
        await api.post('/api/quotas/pagar', { idQuota: id });
        setQuotas(quotas.filter(q => q.id !== id));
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

  const filteredQuotas = quotas.filter(q =>
    q.atleta?.nome.toLowerCase().includes(searchTerm.toLowerCase()) ||
    q.atleta?.nif.includes(searchTerm)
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
        <div className="overflow-x-auto">
          {loading ? (
            <div className="px-6 py-8 text-center text-slate-500">A carregar mensalidades...</div>
          ) : (
            <table className="w-full text-left text-sm whitespace-nowrap">
              <thead className="bg-slate-50 text-slate-500 border-b border-slate-200">
                <tr>
                  <th className="px-6 py-3 font-medium">Atleta</th>
                  <th className="px-6 py-3 font-medium">Período</th>
                  <th className="px-6 py-3 font-medium">Estado</th>
                  <th className="px-6 py-3 font-medium text-right">Ações</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filteredQuotas.map(quota => (
                  <tr key={quota.id} className="hover:bg-slate-50">
                    <td className="px-6 py-4">
                      <p className="font-medium text-slate-800">{quota.atleta?.nome}</p>
                      <p className="text-xs text-slate-500">NIF: {quota.atleta?.nif}</p>
                    </td>
                    <td className="px-6 py-4 text-slate-800 font-medium">
                      {quota.periodo}
                    </td>
                    <td className="px-6 py-4">
                      <Badge variant={quota.estado === 'paga' ? 'success' : 'warning'}>
                        {quota.estado === 'paga' ? 'Paga' : 'Pendente'}
                      </Badge>
                    </td>
                    <td className="px-6 py-4 text-right space-x-2">
                      {quota.estado === 'pendente' && (
                        <>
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
                        </>
                      )}
                    </td>
                  </tr>
                ))}
                {filteredQuotas.length === 0 && (
                  <tr>
                    <td colSpan={4} className="px-6 py-8 text-center text-slate-500">
                      Nenhuma mensalidade pendente encontrada.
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