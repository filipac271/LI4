import React, { useState, useEffect } from 'react';
import { useAppContext } from '../store';
import { UserSquare2, Receipt, Calendar, Download } from 'lucide-react';
import { Link } from 'react-router';
import { PieChart, Pie, Cell, ResponsiveContainer, Tooltip as RechartsTooltip, Legend } from 'recharts';
import { Badge } from '../components/ui';
import { api } from '../../lib/api';

interface PerformanceStat {
  id: string;
  nome: string;
  nif: string;
  assiduidade: number;
  convocacoes: number;
}

interface QuotaResumo {
  periodo: string;
  estado: string;
}

export const Dashboard = () => {
  const { user } = useAppContext();

  const currentMonthStr = (new Date().getMonth() + 1).toString().padStart(2, '0');
  const currentYearStr = new Date().getFullYear().toString();

  const [filterMonth, setFilterMonth] = useState(currentMonthStr);
  const [filterYear, setFilterYear] = useState(currentYearStr);

  const [activeAthletes, setActiveAthletes] = useState(0);
  const [pendingFees, setPendingFees] = useState(0);
  const [upcomingEvents, setUpcomingEvents] = useState(0);
  const [quotas, setQuotas] = useState<QuotaResumo[]>([]);
  const [performanceStats, setPerformanceStats] = useState<PerformanceStat[]>([]);

  // Carregar KPIs
  useEffect(() => {
    const carregar = async () => {
      try {
        const isTreinador = user?.perfil === 'treinador';
        const requests: Promise<any>[] = [
          api.get('/api/atletas'),
          api.get('/api/eventos/proximos'),
        ];
        if (!isTreinador) requests.push(api.get('/api/quotas/pendentes'));

        const [atletas, proximos, quotasPendentes] = await Promise.all(requests);
        setActiveAthletes(atletas.length);
        setUpcomingEvents(proximos.length);
        if (!isTreinador) setPendingFees(quotasPendentes.length);
      } catch (err) {
        console.error('Erro ao carregar KPIs:', err);
      }
    };
    carregar();
  }, [user]);

  // Carregar quotas para o relatório financeiro (só diretor e staff)
  useEffect(() => {
    if (user?.perfil === 'treinador') return;
    const carregar = async () => {
      try {
        const data = await api.get('/api/quotas');
        setQuotas(data);
      } catch (err) {
        console.error('Erro ao carregar quotas:', err);
      }
    };
    carregar();
  }, [user]);

  // Carregar performance dos atletas
  useEffect(() => {
    const carregar = async () => {
      try {
        const atletas = await api.get('/api/atletas');
        const stats = await Promise.all(
          atletas.map(async (a: any) => {
            const [presencas, convocatorias] = await Promise.all([
              api.get(`/api/eventos/${a.id}/presencas`).catch(() => []),
              api.get(`/api/atletas/${a.id}/convocatorias`).catch(() => []),
            ]);

            const total = presencas.length;
            const presentes = presencas.filter((p: any) => p.estado === 'presente').length;
            const assiduidade = total === 0 ? 0 : Math.round((presentes / total) * 100);

            return {
              id: a.id,
              nome: a.nome,
              nif: a.nif,
              assiduidade,
              convocacoes: convocatorias.length,
            };
          })
        );
        setPerformanceStats(stats.sort((a, b) => b.assiduidade - a.assiduidade));
      } catch (err) {
        console.error('Erro ao carregar performance:', err);
      }
    };
    carregar();
  }, []);

  // Filtrar quotas por período
  const periodo = `${filterYear}-${filterMonth}`;
  const filteredQuotas = quotas.filter(q => q.periodo === periodo);
  const paidCount = filteredQuotas.filter(q => q.estado === 'paga').length;
  const pendingCount = filteredQuotas.filter(q => q.estado === 'pendente').length;

  const financialData = [
    { name: 'Pagas', value: paidCount, color: '#10b981' },
    { name: 'Pendentes', value: pendingCount, color: '#f59e0b' }
  ];

  const cards = [
    { title: 'Atletas Ativos', value: activeAthletes, icon: UserSquare2, color: 'text-blue-600', bg: 'bg-blue-100', link: '/dashboard/athletes' },
    ...(user?.perfil !== 'treinador' ? [{ title: 'Mensalidades Pendentes', value: pendingFees, icon: Receipt, color: 'text-red-600', bg: 'bg-red-100', link: '/dashboard/billing' }] : []),
    { title: 'Próximos Eventos', value: upcomingEvents, icon: Calendar, color: 'text-emerald-600', bg: 'bg-emerald-100', link: '/dashboard/schedule' },
  ];

  const handleExportPerformanceCSV = () => {
    let csv = "Atleta,NIF,Assiduidade Treinos (%),Convocações (Qtd)\n";
    performanceStats.forEach(stat => {
      csv += `${stat.nome},${stat.nif},${stat.assiduidade}%,${stat.convocacoes}\n`;
    });
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.setAttribute('download', 'Relatorio_Performance.csv');
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  const handleExportRelatorioMensalPDF = async () => {
    try {
      const response = await fetch(
        `${import.meta.env.VITE_API_URL}/api/quotas/relatorio/mensal/${periodo}`
      );
      if (!response.ok) throw new Error('Erro ao gerar relatório.');
      const blob = await response.blob();
      const url = URL.createObjectURL(blob);
      const link = document.createElement('a');
      link.href = url;
      link.setAttribute('download', `Relatorio_Financeiro_${periodo}.pdf`);
      document.body.appendChild(link);
      link.click();
      document.body.removeChild(link);
    } catch (err) {
      alert('Erro ao gerar relatório financeiro PDF.');
    }
  };

  const handleExportPerformancePDF = async () => {
    try {
      const response = await fetch(
        `${import.meta.env.VITE_API_URL}/api/quotas/relatorio/performance`
      );
      if (!response.ok) throw new Error('Erro ao gerar relatório.');
      const blob = await response.blob();
      const url = URL.createObjectURL(blob);
      const link = document.createElement('a');
      link.href = url;
      link.setAttribute('download', 'Relatorio_Performance.pdf');
      document.body.appendChild(link);
      link.click();
      document.body.removeChild(link);
    } catch (err) {
      alert('Erro ao gerar relatório de performance PDF.');
    }
  };

  return (
    <div className="space-y-6 max-w-6xl mx-auto pb-8">
      <div className="flex items-center justify-between">
        <h1 className="text-2xl font-bold text-slate-900">Olá, {user?.nome}</h1>
        <div className="text-sm text-slate-500 bg-white px-3 py-1.5 rounded-full border border-slate-200 shadow-sm">
          Perfil: <span className="font-semibold text-emerald-700 capitalize">{user?.perfil}</span>
        </div>
      </div>

      {/* Cards KPI */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        {cards.map((card, i) => (
          <Link key={i} to={card.link} className="bg-white rounded-xl p-6 shadow-sm border border-slate-200 hover:shadow-md transition-shadow flex items-center space-x-4">
            <div className={`p-4 rounded-full ${card.bg} ${card.color}`}>
              <card.icon className="h-6 w-6" />
            </div>
            <div>
              <p className="text-sm font-medium text-slate-500">{card.title}</p>
              <h3 className="text-3xl font-bold text-slate-900">{card.value}</h3>
            </div>
          </Link>
        ))}
      </div>

      {/* Analytics */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">

        {/* Relatório Financeiro — apenas diretor e staff */}
        {user?.perfil !== 'treinador' && <div className="bg-white rounded-xl shadow-sm border border-slate-200 overflow-hidden lg:col-span-1 flex flex-col">
          <div className="px-6 py-4 border-b border-slate-100 flex flex-col space-y-3">
            <div className="flex justify-between items-center">
              <h2 className="font-semibold text-slate-900">Relatório Financeiro</h2>
              <button
                onClick={handleExportRelatorioMensalPDF}
                className="text-sm flex items-center text-slate-600 hover:text-emerald-600 transition-colors"
              >
                <Download className="h-4 w-4 mr-1" /> PDF
              </button>
            </div>
            <div className="flex space-x-2">
              <select
                className="h-8 rounded-md border border-slate-300 text-xs px-2 w-full focus:outline-none focus:ring-1 focus:ring-emerald-500"
                value={filterMonth}
                onChange={(e) => setFilterMonth(e.target.value)}
              >
                <option value="01">Janeiro</option>
                <option value="02">Fevereiro</option>
                <option value="03">Março</option>
                <option value="04">Abril</option>
                <option value="05">Maio</option>
                <option value="06">Junho</option>
                <option value="07">Julho</option>
                <option value="08">Agosto</option>
                <option value="09">Setembro</option>
                <option value="10">Outubro</option>
                <option value="11">Novembro</option>
                <option value="12">Dezembro</option>
              </select>
              <select
                className="h-8 rounded-md border border-slate-300 text-xs px-2 w-full focus:outline-none focus:ring-1 focus:ring-emerald-500"
                value={filterYear}
                onChange={(e) => setFilterYear(e.target.value)}
              >
                <option value="2025">2025</option>
                <option value="2026">2026</option>
                <option value="2027">2027</option>
              </select>
            </div>
          </div>
          <div className="p-6 flex-1 flex flex-col justify-center items-center">
            {filteredQuotas.length > 0 ? (
              <>
                <div className="w-full h-56">
                  <ResponsiveContainer width="100%" height="100%">
                    <PieChart>
                      <Pie
                        data={financialData}
                        cx="50%"
                        cy="50%"
                        innerRadius={50}
                        outerRadius={70}
                        paddingAngle={5}
                        dataKey="value"
                      >
                        {financialData.map((entry) => (
                          <Cell key={`cell-${entry.name}`} fill={entry.color} />
                        ))}
                      </Pie>
                      <RechartsTooltip />
                      <Legend verticalAlign="bottom" height={20} />
                    </PieChart>
                  </ResponsiveContainer>
                </div>
                <div className="w-full mt-4 bg-slate-50 p-3 rounded-lg flex justify-between text-sm">
                  <span className="text-emerald-700 font-medium">{paidCount} Pagas</span>
                  <span className="text-amber-600 font-medium">{pendingCount} Pendentes</span>
                </div>
              </>
            ) : (
              <div className="flex items-center justify-center h-56 text-slate-400 text-sm">
                Sem dados para este período.
              </div>
            )}
          </div>
        </div>}

        {/* Performance e Assiduidade */}
        <div className={`bg-white rounded-xl shadow-sm border border-slate-200 overflow-hidden flex flex-col ${user?.perfil === 'treinador' ? 'lg:col-span-3' : 'lg:col-span-2'}`}>
          <div className="px-6 py-4 border-b border-slate-100 flex justify-between items-center">
            <h2 className="font-semibold text-slate-900">Performance e Assiduidade</h2>
            <div className="flex items-center space-x-3">
              <button
                onClick={handleExportPerformanceCSV}
                className="text-sm flex items-center text-slate-600 hover:text-emerald-600 transition-colors"
              >
                <Download className="h-4 w-4 mr-1" /> CSV
              </button>
              <button
                onClick={handleExportPerformancePDF}
                className="text-sm flex items-center text-slate-600 hover:text-emerald-600 transition-colors"
              >
                <Download className="h-4 w-4 mr-1" /> PDF
              </button>
            </div>
          </div>
          <div className="flex-1 overflow-auto max-h-[400px]">
            <table className="w-full text-left text-sm whitespace-nowrap">
              <thead className="bg-slate-50 text-slate-500 border-b border-slate-100 sticky top-0 z-10">
                <tr>
                  <th className="px-6 py-3 font-medium">Atleta</th>
                  <th className="px-6 py-3 font-medium text-center">Presenças (Treinos)</th>
                  <th className="px-6 py-3 font-medium text-center">Convocações (Jogos)</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {performanceStats.map(stat => (
                  <tr key={stat.id} className="hover:bg-slate-50">
                    <td className="px-6 py-4">
                      <p className="font-medium text-slate-800">{stat.nome}</p>
                    </td>
                    <td className="px-6 py-4">
                      <div className="flex items-center justify-center space-x-2">
                        <div className="w-16 h-2 bg-slate-200 rounded-full overflow-hidden">
                          <div
                            className={`h-full ${stat.assiduidade >= 75 ? 'bg-emerald-500' : stat.assiduidade >= 50 ? 'bg-amber-400' : 'bg-red-500'}`}
                            style={{ width: `${stat.assiduidade}%` }}
                          />
                        </div>
                        <span className="w-8 text-right font-medium text-slate-700">{stat.assiduidade}%</span>
                      </div>
                    </td>
                    <td className="px-6 py-4 text-center">
                      <Badge variant="default">{stat.convocacoes} {stat.convocacoes === 1 ? 'jogo' : 'jogos'}</Badge>
                    </td>
                  </tr>
                ))}
                {performanceStats.length === 0 && (
                  <tr>
                    <td colSpan={3} className="px-6 py-8 text-center text-slate-500">
                      Sem dados de performance.
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  );
};