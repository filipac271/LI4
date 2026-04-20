import React, { useEffect, useState } from 'react';
import { useNavigate, useParams } from 'react-router';
import { useForm } from 'react-hook-form';
import { useAppContext } from '../store';
import { Button, Input } from '../components/ui';
import { api } from '../../lib/api';
import type { Escalao } from '../../lib/types';

interface AthleteFormData {
  nome: string;
  dataNascimento: string;
  cc: string;
  nif: string;
  email: string;
  contactoEmergencia: string;
  dadosMedicos: string;
  escalaoId: string;
}

function sugerirEscalao(dataNascimento: string, escaloes: Escalao[]): string {
  if (!dataNascimento) return '';
  const idade = new Date().getFullYear() - new Date(dataNascimento).getFullYear();
  let nomeSugerido: string;
  if (idade <= 12) nomeSugerido = 'Infantis';
  else if (idade <= 14) nomeSugerido = 'Iniciados';
  else if (idade <= 16) nomeSugerido = 'Juvenis';
  else if (idade <= 18) nomeSugerido = 'Juniores';
  else nomeSugerido = 'Seniores';
  const encontrado = escaloes.find(e => e.nome === nomeSugerido);
  return encontrado?.id ?? '';
}

export const AthleteFormPage = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const { user } = useAppContext();
  const isEditing = Boolean(id && id !== 'new');

  const [escaloes, setEscaloes] = useState<Escalao[]>([]);

  const { register, handleSubmit, reset, watch, setValue, formState: { errors } } = useForm<AthleteFormData>();

  const dataNascimento = watch('dataNascimento');

  // Sugerir escalão quando a data de nascimento muda (apenas em modo criação)
  useEffect(() => {
    if (!isEditing && dataNascimento && escaloes.length > 0) {
      const sugestao = sugerirEscalao(dataNascimento, escaloes);
      if (sugestao) setValue('escalaoId', sugestao);
    }
  }, [dataNascimento, escaloes, isEditing, setValue]);

  useEffect(() => {
    if (user?.perfil === 'treinador') {
      navigate('/dashboard/athletes');
    }

    const carregarEscaloes = async () => {
      try {
        const data = await api.get('/api/escaloes');
        setEscaloes(data);
      } catch (err) {
        console.error('Erro ao carregar escalões:', err);
      }
    };
    carregarEscaloes();

    if (isEditing) {
      const carregar = async () => {
        try {
          const atleta = await api.get(`/api/atletas/${id}`);
          reset({
            ...atleta,
            dataNascimento: atleta.dataNascimento,
            escalaoId: atleta.escalao?.id ?? '',
          });
        } catch (err) {
          console.error('Erro ao carregar atleta:', err);
          navigate('/dashboard/athletes');
        }
      };
      carregar();
    }
  }, [id, isEditing, reset, navigate, user]);

  const onSubmit = async (data: AthleteFormData) => {
    try {
      const { escalaoId, ...resto } = data;
      const payload = { ...resto, escalao: { id: escalaoId } };

      if (isEditing) {
        await api.put(`/api/atletas/${id}`, payload);
        alert('Ficha atualizada com sucesso!');
      } else {
        await api.post('/api/atletas', payload);
        alert('Atleta criado e ativado com sucesso!');
      }
      navigate('/dashboard/athletes');
    } catch (err: any) {
      alert(err.message || 'Erro ao gravar atleta.');
    }
  };

  return (
    <div className="max-w-3xl mx-auto space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">
          {isEditing ? 'Editar Ficha de Atleta' : 'Novo Registo de Atleta'}
        </h1>
        <p className="text-sm text-slate-500">
          Preencha todos os dados obrigatórios. Ao gravar, o atleta ficará "Ativo".
        </p>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-6">
        <form onSubmit={handleSubmit(onSubmit)} className="space-y-6">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <Input
              label="Nome Completo *"
              {...register('nome', { required: 'Nome é obrigatório' })}
              error={errors.nome?.message}
            />

            <Input
              label="Data de Nascimento *"
              type="date"
              {...register('dataNascimento', { required: 'Data de nascimento é obrigatória' })}
              error={errors.dataNascimento?.message}
            />

            <Input
              label="Cartão de Cidadão *"
              {...register('cc', { required: 'CC é obrigatório' })}
              error={errors.cc?.message}
            />

            <Input
              label="NIF *"
              maxLength={9}
              {...register('nif', {
                required: 'NIF é obrigatório',
                pattern: { value: /^[0-9]{9}$/, message: 'O NIF deve conter 9 dígitos numéricos' }
              })}
              error={errors.nif?.message}
            />

            <Input
              label="E-mail *"
              type="email"
              {...register('email', {
                required: 'E-mail é obrigatório',
                pattern: { value: /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/, message: 'E-mail inválido' }
              })}
              error={errors.email?.message}
            />

            <Input
              label="Contacto de Emergência *"
              {...register('contactoEmergencia', { required: 'Contacto obrigatório' })}
              error={errors.contactoEmergencia?.message}
            />

            <div className="flex flex-col space-y-1">
              <label className="block text-sm font-medium text-slate-700">
                Escalão *
                {!isEditing && dataNascimento && (
                  <span className="ml-2 text-xs text-emerald-600 font-normal">sugestão automática</span>
                )}
              </label>
              <select
                className="h-10 rounded-md border border-slate-300 px-3 text-sm focus:outline-none focus:ring-2 focus:ring-emerald-500"
                {...register('escalaoId', { required: 'Escalão é obrigatório' })}
              >
                <option value="">Selecionar escalão...</option>
                {escaloes.map(e => (
                  <option key={e.id} value={e.id}>{e.nome}</option>
                ))}
              </select>
              {errors.escalaoId && (
                <p className="text-xs text-red-500">{errors.escalaoId.message}</p>
              )}
            </div>
          </div>

          <div className="w-full">
            <label className="block text-sm font-medium text-slate-700 mb-1">Dados Médicos Relevantes</label>
            <textarea
              className="w-full rounded-md border border-slate-300 px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-emerald-500 min-h-[100px]"
              placeholder="Alergias, lesões crónicas, etc. Indique 'Nenhum' se não aplicável."
              {...register('dadosMedicos')}
            />
          </div>

          <div className="flex justify-end space-x-3 pt-4 border-t border-slate-100">
            <Button type="button" variant="secondary" onClick={() => navigate('/dashboard/athletes')}>Cancelar</Button>
            <Button type="submit">Gravar Dados</Button>
          </div>
        </form>
      </div>
    </div>
  );
};
