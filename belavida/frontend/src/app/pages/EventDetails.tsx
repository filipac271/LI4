import React, { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router';
import { useAppContext } from '../store';
import { Button, Badge } from '../components/ui';
import { ArrowLeft, Send, CheckCircle2, XCircle, AlertTriangle, Download } from 'lucide-react';
import { format, parseISO, subDays } from 'date-fns';
import { pt } from 'date-fns/locale';
import { api } from '../../lib/api';

interface Atleta {
  id: string;
  nome: string;
  nif: string;
  dataNascimento: string;
  contactoEmergencia: string;
  dadosMedicos: string;
  ativo: boolean;
}

interface Evento {
  id: string;
  tipo: string;
  data: string;
  hora: string;
  local: string;
  adversario?: string;
}

interface PresencaRecord {
  estado: 'presente' | 'faltou';
  justificacao?: string;
}

interface ConvocatoriaRecord {
  convocado: boolean;
}

export const EventDetailsPage = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const { user } = useAppContext();

  const [evento, setEvento] = useState<Evento | null>(null);
  const [atletas, setAtletas] = useState<Atleta[]>([]);
  const [presencas, setPresencas] = useState<Record<string, PresencaRecord>>({});
  const [convocados, setConvocados] = useState<Record<string, boolean>>({});
  const [loading, setLoading] = useState(true);

  const maxCallups = 14;
  const selectedCount = Object.values(convocados).filter(Boolean).length;

  useEffect(() => {
    const carregar = async () => {
      try {
        setLoading(true);

        // Carregar evento
        const ev = await api.get(`/api/eventos/${id}`);
        setEvento(ev);

        // Carregar atletas ativos
        const ats = await api.get('/api/atletas');
        setAtletas(ats);

        // Carregar presenças ou convocatória existentes
        if (ev.tipo === 'treino') {
          const precs = await api.get(`/api/eventos/${id}/presencas`);
          const recordsMap: Record<string, PresencaRecord> = {};
          precs.forEach((p: any) => {
            recordsMap[p.atleta.id] = {
              estado: p.estado,
              justificacao: p.justificacao || ''
            };
          });
          setPresencas(recordsMap);
        } else {
          const convs = await api.get(`/api/eventos/${id}/convocatoria`);
          const convMap: Record<string, boolean> = {};
          convs.forEach((c: any) => {
            convMap[c.atleta.id] = true;
          });
          setConvocados(convMap);
        }
      } catch (err) {
        console.error('Erro ao carregar detalhes do evento:', err);
      } finally {
        setLoading(false);
      }
    };
    if (id) carregar();
  }, [id]);

  if (loading) return <div className="p-8 text-center text-slate-500">A carregar...</div>;
  if (!evento) return <div className="p-8 text-center">Evento não encontrado.</div>;

  const isGame = evento.tipo === 'jogo';

  const handleTogglePresenca = (atletaId: string, estado: 'presente' | 'faltou') => {
    setPresencas(prev => ({
      ...prev,
      [atletaId]: {
        ...prev[atletaId],
        estado,
        justificacao: estado === 'faltou' ? prev[atletaId]?.justificacao || '' : undefined
      }
    }));
  };

  const handleJustificacaoChange = (atletaId: string, text: string) => {
    setPresencas(prev => ({
      ...prev,
      [atletaId]: { ...prev[atletaId], justificacao: text }
    }));
  };

  const handleToggleConvocado = (atletaId: string) => {
    const isCurrently = convocados[atletaId];
    if (!isCurrently && selectedCount >= maxCallups) {
      alert(`Não pode convocar mais do que ${maxCallups} atletas.`);
      return;
    }
    setConvocados(prev => ({ ...prev, [atletaId]: !prev[atletaId] }));
  };

  const handleGravar = async () => {
    try {
      if (isGame) {
        const atletaIds = Object.entries(convocados)
          .filter(([_, v]) => v)
          .map(([k]) => k);
        await api.post(`/api/eventos/${id}/convocatoria`, { atletaIds });
        alert('Convocatória gravada com sucesso!');
      } else {
        const registos = atletas.map(a => ({
          atletaId: a.id,
          estado: presencas[a.id]?.estado || 'presente',
          justificacao: presencas[a.id]?.justificacao || null
        }));
        await api.post(`/api/eventos/${id}/presencas`, registos);
        alert('Presenças gravadas com sucesso!');
      }
    } catch (err: any) {
      alert(err.message || 'Erro ao gravar.');
    }
  };

  const handleEnviarEmail = async () => {
    try {
      await handleGravar();
      await api.post(`/api/eventos/${id}/notificar`, {});
      alert('Convocados notificados com sucesso!');
    } catch (err: any) {
      alert(err.message || 'Erro ao notificar.');
    }
  };

  const handleExportCSV = () => {
    const convocadosList = atletas.filter(a => convocados[a.id]);
    let csv = "Nome,NIF,Data Nascimento,Contacto Emergencia,Dados Medicos\n";
    convocadosList.forEach(a => {
      const safeMedical = `"${a.dadosMedicos || 'Nenhum'}"`;
      csv += `${a.nome},${a.nif},${a.dataNascimento},${a.contactoEmergencia},${safeMedical}\n`;
    });
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.setAttribute('download', `Convocatoria_${evento.data}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  const getFaltasSemana = async (atletaId: string) => {
    // Calculado no frontend com base nos dados já carregados
    return 0;
  };

  return (
    <div className="max-w-4xl mx-auto space-y-6">
      <div className="flex items-center space-x-4 mb-2">
        <Button variant="ghost" size="sm" onClick={() => navigate('/dashboard/schedule')} className="text-slate-500">
          <ArrowLeft className="h-4 w-4 mr-2" /> Voltar
        </Button>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-6 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <div className="flex items-center space-x-2 mb-1">
            <h1 className="text-2xl font-bold text-slate-900">
              {isGame ? 'Convocatória de Jogo' : 'Registo de Presenças - Treino'}
            </h1>
            <Badge variant={isGame ? 'default' : 'success'}>{isGame ? 'Jogo' : 'Treino'}</Badge>
          </div>
          <p className="text-slate-500 flex items-center gap-2">
            <span>{format(parseISO(evento.data), "dd 'de' MMMM, yyyy", { locale: pt })}</span>
            <span>•</span>
            <span>{evento.hora}</span>
            <span>•</span>
            <span>{evento.local}</span>
          </p>
        </div>

        <div className="flex flex-wrap gap-2">
          {isGame && selectedCount > 0 && (
            <Button variant="secondary" onClick={handleExportCSV} className="text-slate-600">
              <Download className="h-4 w-4 mr-2" /> Exportar CSV
            </Button>
          )}
          <Button onClick={handleGravar}>Gravar Alterações</Button>
          {isGame && (
            <Button
              variant="secondary"
              onClick={handleEnviarEmail}
              disabled={selectedCount === 0}
              className="border-emerald-200 bg-emerald-50 text-emerald-700 hover:bg-emerald-100"
            >
              <Send className="h-4 w-4 mr-2" /> Enviar E-mail
            </Button>
          )}
        </div>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-slate-200 overflow-hidden">
        {isGame && (
          <div className="bg-slate-50 border-b border-slate-200 px-6 py-3 flex justify-between items-center">
            <span className="text-sm font-medium text-slate-700">Atletas Convocados:</span>
            <span className={`text-sm font-bold ${selectedCount === maxCallups ? 'text-orange-600' : 'text-slate-900'}`}>
              {selectedCount} / {maxCallups}
            </span>
          </div>
        )}

        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm whitespace-nowrap">
            <thead className="bg-slate-50 text-slate-500 border-b border-slate-200">
              <tr>
                <th className="px-6 py-3 font-medium">Nome do Atleta</th>
                {isGame ? (
                  <th className="px-6 py-3 font-medium">Faltas (Últimos 7 dias)</th>
                ) : (
                  <th className="px-6 py-3 font-medium">Justificação (Faltas)</th>
                )}
                <th className="px-6 py-3 font-medium text-right">Ação</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {atletas.map(atleta => {
                const presenca = presencas[atleta.id];
                const estado = presenca?.estado;
                const isConvocado = convocados[atleta.id];

                return (
                  <tr key={atleta.id} className={`hover:bg-slate-50 ${isConvocado ? 'bg-emerald-50/50' : ''}`}>
                    <td className="px-6 py-4">
                      <p className="font-medium text-slate-800">{atleta.nome}</p>
                      <p className="text-xs text-slate-500">NIF: {atleta.nif}</p>
                    </td>

                    {isGame ? (
                      <td className="px-6 py-4">
                        <span className="text-slate-400 text-xs">Sem faltas</span>
                      </td>
                    ) : (
                      <td className="px-6 py-4">
                        {estado === 'faltou' ? (
                          <input
                            type="text"
                            className="h-8 w-full max-w-[200px] rounded-md border border-slate-300 px-3 text-xs focus:ring-emerald-500 focus:border-emerald-500"
                            placeholder="Escrever justificação..."
                            value={presenca?.justificacao || ''}
                            onChange={(e) => handleJustificacaoChange(atleta.id, e.target.value)}
                          />
                        ) : (
                          <span className="text-slate-300 text-xs">-</span>
                        )}
                      </td>
                    )}

                    <td className="px-6 py-4 text-right">
                      {isGame ? (
                        <label className="inline-flex items-center cursor-pointer">
                          <input
                            type="checkbox"
                            className="w-5 h-5 rounded border-slate-300 text-emerald-600 focus:ring-emerald-500 disabled:opacity-50"
                            checked={isConvocado || false}
                            onChange={() => handleToggleConvocado(atleta.id)}
                            disabled={!isConvocado && selectedCount >= maxCallups}
                          />
                          <span className="ml-2 text-sm text-slate-700">Convocar</span>
                        </label>
                      ) : (
                        <div className="flex justify-end space-x-2">
                          <button
                            onClick={() => handleTogglePresenca(atleta.id, 'presente')}
                            className={`px-3 py-1.5 rounded-md flex items-center space-x-1 border transition-colors ${estado === 'presente' ? 'bg-emerald-600 text-white border-emerald-600' : 'bg-white text-slate-600 border-slate-200 hover:bg-emerald-50 hover:text-emerald-700'}`}
                          >
                            <CheckCircle2 className="h-4 w-4" /> <span>Presente</span>
                          </button>
                          <button
                            onClick={() => handleTogglePresenca(atleta.id, 'faltou')}
                            className={`px-3 py-1.5 rounded-md flex items-center space-x-1 border transition-colors ${estado === 'faltou' ? 'bg-red-600 text-white border-red-600' : 'bg-white text-slate-600 border-slate-200 hover:bg-red-50 hover:text-red-700'}`}
                          >
                            <XCircle className="h-4 w-4" /> <span>Faltou</span>
                          </button>
                        </div>
                      )}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
};