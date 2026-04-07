import React from 'react';
import { useNavigate } from 'react-router';
import { useForm } from 'react-hook-form';
import { useAppContext } from '../store';
import { Button, Input, Select, Badge } from '../components/ui';
import { MapPin, Clock, Plus, Users } from 'lucide-react';
import { format, parseISO } from 'date-fns';
import { pt } from 'date-fns/locale';
import { api } from '../../lib/api';

interface Evento {
  id: string;
  tipo: string;
  data: string;
  hora: string;
  local: string;
  adversario?: string;
  resultado?: string;
}

export const SchedulePage = () => {
  const navigate = useNavigate();
  const { user } = useAppContext();
  const [showForm, setShowForm] = React.useState(false);
  const [eventos, setEventos] = React.useState<Evento[]>([]);
  const [loading, setLoading] = React.useState(true);

  const { register, handleSubmit, reset, watch, formState: { errors } } = useForm();

  // Carregar eventos do backend
  React.useEffect(() => {
    const carregar = async () => {
      try {
        setLoading(true);
        const data = await api.get('/api/eventos');
        setEventos(data);
      } catch (err) {
        console.error('Erro ao carregar eventos:', err);
      } finally {
        setLoading(false);
      }
    };
    carregar();
  }, []);

  const onSubmit = async (data: any) => {
    try {
      if (data.isRecurring) {
        // Gerar 4 ocorrências semanais
        let baseDate = new Date(data.data);
        for (let i = 0; i < 4; i++) {
          let currentDate = new Date(baseDate);
          currentDate.setDate(currentDate.getDate() + (i * 7));
          await api.post('/api/eventos', {
            tipo: data.tipo,
            data: currentDate.toISOString().split('T')[0],
            hora: data.hora,
            local: data.local,
          });
        }
        alert('Treinos recorrentes (4 semanas) gerados com sucesso!');
      } else {
        await api.post('/api/eventos', {
          tipo: data.tipo,
          data: data.data,
          hora: data.hora,
          local: data.local,
          adversario: data.adversario || null,
        });
        alert('Evento criado com sucesso!');
      }
      // Recarregar eventos
      const novosEventos = await api.get('/api/eventos');
      setEventos(novosEventos);
      reset();
      setShowForm(false);
    } catch (err: any) {
      alert(err.message || 'Erro ao criar evento.');
    }
  };

  const sortedEventos = [...eventos].sort((a, b) =>
    new Date(a.data).getTime() - new Date(b.data).getTime()
  );

  return (
    <div className="max-w-6xl mx-auto space-y-6">
      <div className="flex justify-between items-center">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Agenda e Ocorrências</h1>
          <p className="text-sm text-slate-500">Marcação de Treinos e Jogos.</p>
        </div>
        {!showForm && user?.perfil === 'treinador' && (
          <Button onClick={() => setShowForm(true)} className="flex items-center space-x-2">
            <Plus className="h-4 w-4" />
            <span>Novo Evento</span>
          </Button>
        )}
      </div>

      {showForm && (
        <div className="bg-white p-6 rounded-xl shadow-sm border border-slate-200">
          <h2 className="text-lg font-semibold mb-4 border-b border-slate-100 pb-2">Planear Evento</h2>
          <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <Select label="Tipo de Evento *" {...register('tipo', { required: true })}>
                <option value="treino">Treino</option>
                <option value="jogo">Jogo</option>
              </Select>

              <Input label="Data *" type="date" {...register('data', { required: true })} />

              <Input label="Hora *" type="time" {...register('hora', { required: true })} />

              <Input label="Local *" placeholder="ex: Campo Principal" {...register('local', { required: true })} />

              {watch('tipo') === 'jogo' && (
                <Input label="Adversário" placeholder="ex: Clube Rival" {...register('adversario')} />
              )}
            </div>

            {watch('tipo') === 'treino' && (
              <div className="flex items-center space-x-2 pt-2">
                <input
                  type="checkbox"
                  id="isRecurring"
                  {...register('isRecurring')}
                  className="rounded border-slate-300 text-emerald-600 focus:ring-emerald-500"
                />
                <label htmlFor="isRecurring" className="text-sm font-medium text-slate-700">
                  Repetir semanalmente (gera 4 ocorrências)
                </label>
              </div>
            )}

            <div className="flex space-x-3 pt-4 border-t border-slate-100">
              <Button type="submit">Gravar Evento</Button>
              <Button type="button" variant="secondary" onClick={() => { reset(); setShowForm(false); }}>
                Cancelar
              </Button>
            </div>
          </form>
        </div>
      )}

      {loading ? (
        <div className="p-8 text-center text-slate-500 bg-white rounded-xl border border-slate-200">
          A carregar eventos...
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4">
          {sortedEventos.map(ev => {
            const evDate = parseISO(ev.data);
            const isPast = evDate < new Date(new Date().setHours(0, 0, 0, 0));

            return (
              <div key={ev.id} className={`bg-white p-5 rounded-xl border flex flex-col md:flex-row md:items-center justify-between gap-4 ${isPast ? 'border-slate-100 opacity-60' : 'border-slate-200 shadow-sm'}`}>
                <div className="flex items-center space-x-5">
                  <div className={`p-4 rounded-xl flex flex-col items-center justify-center min-w-[80px] ${ev.tipo === 'jogo' ? 'bg-blue-50 text-blue-700' : 'bg-emerald-50 text-emerald-700'}`}>
                    <span className="text-sm font-semibold uppercase">{format(evDate, 'MMM', { locale: pt })}</span>
                    <span className="text-2xl font-bold leading-none">{format(evDate, 'dd')}</span>
                  </div>
                  <div>
                    <div className="flex items-center space-x-2 mb-1">
                      <h3 className="font-bold text-slate-900 text-lg">
                        {ev.tipo === 'jogo' ? 'Jogo Oficial' : 'Sessão de Treino'}
                      </h3>
                      <Badge variant={ev.tipo === 'jogo' ? 'default' : 'success'}>
                        {ev.tipo === 'jogo' ? 'Jogo' : 'Treino'}
                      </Badge>
                    </div>
                    <div className="flex flex-wrap items-center gap-4 text-sm text-slate-500">
                      <div className="flex items-center">
                        <Clock className="h-4 w-4 mr-1.5" /> {ev.hora}
                      </div>
                      <div className="flex items-center">
                        <MapPin className="h-4 w-4 mr-1.5" /> {ev.local}
                      </div>
                      {ev.adversario && (
                        <div className="flex items-center">
                          vs {ev.adversario}
                        </div>
                      )}
                    </div>
                  </div>
                </div>
                <div className="flex shrink-0 space-x-2">
                  <Button
                    variant="secondary"
                    size="sm"
                    onClick={() => navigate(`/dashboard/schedule/${ev.id}`)}
                    className="bg-white"
                  >
                    <Users className="h-4 w-4 mr-1.5" />
                    {ev.tipo === 'jogo' ? 'Convocatória' : 'Presenças'}
                  </Button>
                </div>
              </div>
            );
          })}
          {sortedEventos.length === 0 && (
            <div className="p-8 text-center text-slate-500 bg-white rounded-xl border border-slate-200">
              Nenhum evento agendado.
            </div>
          )}
        </div>
      )}
    </div>
  );
};