import React, { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router';
import { useAppContext } from '../store';
import { Button, Badge } from '../components/ui';
import { ArrowLeft, Send, CheckCircle2, XCircle, Download } from 'lucide-react';
import { format, parseISO } from 'date-fns';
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

interface SetJogo {
  numeroSet: number;
  pontosBelavida: number;
  pontosAdversario: number;
}

interface Resultado {
  id?: string;
  setsBelavida: number;
  setsAdversario: number;
  sets: SetJogo[];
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
  const [resultado, setResultado] = useState<Resultado | null>(null);
  const [editandoResultado, setEditandoResultado] = useState(false);
  const [numSets, setNumSets] = useState(3);

  const maxCallups = 14;
  const selectedCount = Object.values(convocados).filter(Boolean).length;

  useEffect(() => {
    if (!id) return;
    let cancelled = false;
    const carregar = async () => {
      try {
        setLoading(true);

        const ev = await api.get(`/api/eventos/${id}`);
        if (cancelled) return;
        setEvento(ev);

        const ats = await api.get(`/api/atletas/por-evento/${id}`);
        if (cancelled) return;
        setAtletas(ats);

        if (ev.tipo === 'treino') {
          const precs = await api.get(`/api/eventos/${id}/presencas`);
          if (cancelled) return;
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
          if (cancelled) return;
          const convMap: Record<string, boolean> = {};
          convs.forEach((c: any) => {
            convMap[c.atleta.id] = true;
          });
          setConvocados(convMap);

          try {
            const res = await api.get(`/api/eventos/${id}/resultado`);
            if (!cancelled && res) setResultado(res);
          } catch {
            if (!cancelled) setResultado(null);
          }
        }
      } catch (err) {
        if (!cancelled) console.error('Erro ao carregar detalhes do evento:', err);
      } finally {
        if (!cancelled) setLoading(false);
      }
    };
    carregar();
    return () => { cancelled = true; };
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

  const atualizarSet = (index: number, campo: 'pontosBelavida' | 'pontosAdversario', valor: number) => {
    if (!resultado) return;
    const novos = resultado.sets.map((s, i) =>
      i === index ? { ...s, [campo]: valor } : s
    );
    const setsBelavida = novos.filter(s => s.pontosBelavida > s.pontosAdversario).length;
    const setsAdversario = novos.filter(s => s.pontosAdversario > s.pontosBelavida).length;
    setResultado({ ...resultado, sets: novos, setsBelavida, setsAdversario });
  };

  const iniciarEdicaoResultado = () => {
    if (!resultado) {
      setResultado({
        setsBelavida: 0,
        setsAdversario: 0,
        sets: Array(numSets).fill(null).map((_, i) => ({
          numeroSet: i + 1,
          pontosBelavida: 0,
          pontosAdversario: 0
        }))
      });
    }
    setEditandoResultado(true);
  };

  const validarResultado = (): string | null => {
    if (!resultado) return 'Sem resultado para validar.';

    for (let i = 0; i < resultado.sets.length; i++) {
      const set = resultado.sets[i];
      const pontuacaoMaxima = i === 4 ? 15 : 25;
      const maiorPontuacao = Math.max(set.pontosBelavida, set.pontosAdversario);
      const menorPontuacao = Math.min(set.pontosBelavida, set.pontosAdversario);
      const diferenca = maiorPontuacao - menorPontuacao;

      if (set.pontosBelavida < 0 || set.pontosAdversario < 0) {
        return `Set ${i + 1}: a pontuação não pode ser negativa.`;
      }
      if (set.pontosBelavida === set.pontosAdversario) {
        return `Set ${i + 1}: o set não pode terminar empatado — é necessária uma diferença de 2 pontos.`;
      }
      if (diferenca < 2) {
        return `Set ${i + 1}: é necessária uma diferença mínima de 2 pontos para ganhar o set.`;
      }
      if (maiorPontuacao < pontuacaoMaxima) {
        return `Set ${i + 1}: o vencedor precisa de pelo menos ${pontuacaoMaxima} pontos.`;
      }
      if (maiorPontuacao > pontuacaoMaxima && menorPontuacao !== maiorPontuacao - 2) {
        return `Set ${i + 1}: em prolongamento a diferença tem de ser exatamente de 2 pontos (ex: 26-24, 27-25).`;
      }
      if (maiorPontuacao === pontuacaoMaxima && menorPontuacao > pontuacaoMaxima - 2) {
        return `Set ${i + 1}: se o set termina ${pontuacaoMaxima}-${menorPontuacao}, é necessário continuar até haver diferença de 2 pontos.`;
      }
    }
    return null;
  };

  const handleGravarResultado = async () => {
    if (!resultado) return;

    const erro = validarResultado();
    if (erro) {
      alert(`Resultado inválido: ${erro}`);
      return;
    }

    try {
      const res = await api.post(`/api/eventos/${id}/resultado`, {
        setsBelavida: resultado.setsBelavida,
        setsAdversario: resultado.setsAdversario,
        sets: resultado.sets.map(s => ({
          belavida: s.pontosBelavida,
          adversario: s.pontosAdversario
        }))
      });
      
      const setsFinais = res.sets || resultado.sets;
      
      // Recalcular sempre no frontend para garantir que está correto
      const setsBelavida = setsFinais.filter((s: SetJogo) => s.pontosBelavida > s.pontosAdversario).length;
      const setsAdversario = setsFinais.filter((s: SetJogo) => s.pontosAdversario > s.pontosBelavida).length;
      
      setResultado({
        ...res,
        sets: setsFinais,
        setsBelavida,
        setsAdversario
      });
      alert('Resultado gravado com sucesso!');
      setEditandoResultado(false);
    } catch (err: any) {
      alert(err.message || 'Erro ao gravar resultado.');
    }
  };

  return (
    <div className="max-w-4xl mx-auto space-y-6">
      <div className="flex items-center space-x-4 mb-2">
        <Button variant="ghost" size="sm" onClick={() => navigate('/dashboard/schedule')} className="text-slate-500">
          <ArrowLeft className="h-4 w-4 mr-2" /> Voltar
        </Button>
      </div>

      {/* Cabeçalho do evento */}
      <div className="bg-white rounded-xl shadow-sm border border-slate-200 overflow-hidden">
        <div className={`h-2 w-full ${isGame ? 'bg-blue-500' : 'bg-emerald-500'}`} />
        <div className="p-6">
          <div className="flex items-center space-x-3 mb-4">
            <h1 className="text-2xl font-bold text-slate-900">
              {isGame ? 'Convocatória de Jogo' : 'Registo de Presenças'}
            </h1>
            <Badge variant={isGame ? 'default' : 'success'}>
              {isGame ? 'Jogo' : 'Treino'}
            </Badge>
          </div>

          <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mb-6">
            <div className="bg-slate-50 rounded-lg p-3">
              <p className="text-xs text-slate-400 mb-1">Data</p>
              <p className="text-sm font-semibold text-slate-800">
                {format(parseISO(evento.data), "dd 'de' MMMM, yyyy", { locale: pt })}
              </p>
            </div>
            <div className="bg-slate-50 rounded-lg p-3">
              <p className="text-xs text-slate-400 mb-1">Hora</p>
              <p className="text-sm font-semibold text-slate-800">{evento.hora}</p>
            </div>
            <div className="bg-slate-50 rounded-lg p-3">
              <p className="text-xs text-slate-400 mb-1">Local</p>
              <p className="text-sm font-semibold text-slate-800">{evento.local}</p>
            </div>
            {isGame && (
              <div className="bg-blue-50 rounded-lg p-3">
                <p className="text-xs text-blue-400 mb-1">Adversário</p>
                <p className="text-sm font-semibold text-blue-800">
                  {evento.adversario || 'Por definir'}
                </p>
              </div>
            )}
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
      </div>

      {/* Tabela de convocatória / presenças */}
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

      {/* Resultado do Jogo */}
      {isGame && (
        <div className="bg-white rounded-xl shadow-sm border border-slate-200 overflow-hidden">
          <div className="px-6 py-4 border-b border-slate-100 flex justify-between items-center">
            <h2 className="font-semibold text-slate-900">Resultado do Jogo</h2>
            {!editandoResultado && (
              <Button variant="secondary" size="sm" onClick={iniciarEdicaoResultado}>
                {resultado ? 'Editar Resultado' : 'Registar Resultado'}
              </Button>
            )}
          </div>

          <div className="p-6">
            {/* Sem resultado */}
            {!editandoResultado && !resultado && (
              <p className="text-slate-400 text-sm text-center">
                Ainda não foi registado nenhum resultado para este jogo.
              </p>
            )}

            {/* Mostrar resultado gravado */}
            {!editandoResultado && resultado && (
              <div className="space-y-4">
                <div className="flex items-center justify-center space-x-8">
                  <div className="text-center">
                    <p className="text-sm text-slate-500 mb-1">BelaVida</p>
                    <p className="text-5xl font-bold text-emerald-600">{resultado.setsBelavida}</p>
                  </div>
                  <p className="text-2xl font-bold text-slate-300">vs</p>
                  <div className="text-center">
                    <p className="text-sm text-slate-500 mb-1">{evento.adversario || 'Adversário'}</p>
                    <p className="text-5xl font-bold text-slate-700">{resultado.setsAdversario}</p>
                  </div>
                </div>

                <div className="mt-2 text-center">
                  {resultado.setsBelavida > resultado.setsAdversario ? (
                    <span className="inline-block bg-emerald-100 text-emerald-700 text-sm font-bold px-4 py-1 rounded-full">
                      🏆 Vitória
                    </span>
                  ) : resultado.setsAdversario > resultado.setsBelavida ? (
                    <span className="inline-block bg-red-100 text-red-700 text-sm font-bold px-4 py-1 rounded-full">
                      Derrota
                    </span>
                  ) : (
                    <span className="inline-block bg-slate-100 text-slate-700 text-sm font-bold px-4 py-1 rounded-full">
                      Empate
                    </span>
                  )}
                </div>

                <table className="w-full text-sm text-center mt-4">
                  <thead className="bg-slate-50 text-slate-500">
                    <tr>
                      <th className="px-4 py-2 font-medium">Set</th>
                      <th className="px-4 py-2 font-medium">BelaVida</th>
                      <th className="px-4 py-2 font-medium">{evento.adversario || 'Adversário'}</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {resultado.sets.map((set, i) => (
                      <tr key={i} className="hover:bg-slate-50">
                        <td className="px-4 py-2 font-medium text-slate-700">Set {set.numeroSet}</td>
                        <td className={`px-4 py-2 font-bold ${set.pontosBelavida > set.pontosAdversario ? 'text-emerald-600' : 'text-slate-500'}`}>
                          {set.pontosBelavida}
                        </td>
                        <td className={`px-4 py-2 font-bold ${set.pontosAdversario > set.pontosBelavida ? 'text-red-500' : 'text-slate-500'}`}>
                          {set.pontosAdversario}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}

            {/* Formulário de edição */}
            {editandoResultado && (
              <div className="space-y-4">
                <div className="flex items-center space-x-3">
                  <label className="text-sm font-medium text-slate-700">Número de sets jogados:</label>
                  <select
                    className="h-8 rounded-md border border-slate-300 text-sm px-2"
                    value={numSets}
                    onChange={(e) => {
                      const n = parseInt(e.target.value);
                      setNumSets(n);
                      setResultado(prev => {
                        const novos = Array(n).fill(null).map((_, i) => ({
                          numeroSet: i + 1,
                          pontosBelavida: prev?.sets[i]?.pontosBelavida || 0,
                          pontosAdversario: prev?.sets[i]?.pontosAdversario || 0,
                        }));
                        const setsBelavida = novos.filter(s => s.pontosBelavida > s.pontosAdversario).length;
                        const setsAdversario = novos.filter(s => s.pontosAdversario > s.pontosBelavida).length;
                        return { ...prev!, sets: novos, setsBelavida, setsAdversario };
                      });
                    }}
                  >
                    <option value={3}>3 sets</option>
                    <option value={4}>4 sets</option>
                    <option value={5}>5 sets</option>
                  </select>
                </div>

                <table className="w-full text-sm text-center">
                  <thead className="bg-slate-50 text-slate-500">
                    <tr>
                      <th className="px-4 py-2 font-medium">Set</th>
                      <th className="px-4 py-2 font-medium">BelaVida</th>
                      <th className="px-4 py-2 font-medium">{evento.adversario || 'Adversário'}</th>
                      <th className="px-4 py-2 font-medium text-xs text-slate-400">Pontos máx.</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {resultado?.sets.map((set, i) => (
                      <tr key={i}>
                        <td className="px-4 py-2 font-medium text-slate-700">Set {set.numeroSet}</td>
                        <td className="px-4 py-2">
                          <input
                            type="number"
                            min={0}
                            className="w-16 h-8 text-center rounded-md border border-slate-300 text-sm"
                            value={set.pontosBelavida}
                            onChange={(e) => atualizarSet(i, 'pontosBelavida', parseInt(e.target.value) || 0)}
                          />
                        </td>
                        <td className="px-4 py-2">
                          <input
                            type="number"
                            min={0}
                            className="w-16 h-8 text-center rounded-md border border-slate-300 text-sm"
                            value={set.pontosAdversario}
                            onChange={(e) => atualizarSet(i, 'pontosAdversario', parseInt(e.target.value) || 0)}
                          />
                        </td>
                        <td className="px-4 py-2 text-xs text-slate-400">
                          {i === 4 ? '15 pts' : '25 pts'}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>

                {resultado && (
                  <div className="space-y-2">
                    <div className="bg-slate-50 rounded-lg p-3 text-center text-sm">
                      <span className="font-bold text-emerald-600">BelaVida: {resultado.setsBelavida} sets</span>
                      <span className="mx-3 text-slate-400">vs</span>
                      <span className="font-bold text-slate-700">{evento.adversario || 'Adversário'}: {resultado.setsAdversario} sets</span>
                    </div>
                    <p className="text-xs text-slate-400 text-center">
                      Sets 1-4: ganhar com mínimo 25 pontos e diferença de 2 • 5º set: mínimo 15 pontos e diferença de 2
                    </p>
                  </div>
                )}

                <div className="flex space-x-3 pt-2">
                  <Button onClick={handleGravarResultado}>Gravar Resultado</Button>
                  <Button variant="secondary" onClick={() => setEditandoResultado(false)}>Cancelar</Button>
                </div>
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  );
};