import React from 'react';
import { Navigate } from 'react-router';
import { useForm } from 'react-hook-form';
import { useAppContext } from '../store';
import { Button, Input, Select, Badge } from '../components/ui';
import { UserPlus, UserX } from 'lucide-react';
import { supabase } from '../../lib/supabase';
import { api } from '../../lib/api';

interface Utilizador {
  id: string;
  nome: string;
  email: string;
  perfil: string;
  ativo: boolean;
}

export const UsersPage = () => {
  const { user } = useAppContext();
  const [showForm, setShowForm] = React.useState(false);
  const [utilizadores, setUtilizadores] = React.useState<Utilizador[]>([]);
  const [loading, setLoading] = React.useState(true);

  const { register, handleSubmit, reset, formState: { errors } } = useForm<{
    nome: string;
    email: string;
    perfil: string;
    password: string;
  }>();

  if (user?.perfil !== 'diretor') {
    return <Navigate to="/dashboard" replace />;
  }

  React.useEffect(() => {
    const carregar = async () => {
      try {
        setLoading(true);
        const data = await api.get('/api/utilizadores');
        setUtilizadores(data);
      } catch (err) {
        console.error('Erro ao carregar utilizadores:', err);
      } finally {
        setLoading(false);
      }
    };
    carregar();
  }, []);

  const onSubmit = async (data: any) => {
    try {
      // Passo 1 — Criar conta no Supabase Auth
      const { data: authData, error: authError } = await supabase.auth.admin.createUser({
        email: data.email,
        password: data.password,
        email_confirm: true,
      });

      if (authError) throw authError;

      // Passo 2 — Inserir na tabela utilizadores via Supabase
      const { error: dbError } = await supabase
        .from('utilizadores')
        .insert({
          id: authData.user.id,
          nome: data.nome,
          email: data.email,
          perfil: data.perfil,
          ativo: true,
        });

      if (dbError) throw dbError;

      alert('Utilizador criado com sucesso!');
      reset();
      setShowForm(false);

      // Recarregar lista
      const novos = await api.get('/api/utilizadores');
      setUtilizadores(novos);
    } catch (err: any) {
      alert(err.message || 'Erro ao criar utilizador.');
    }
  };

  const desativar = async (id: string, nome: string) => {
    if (window.confirm(`Tem a certeza que deseja desativar o acesso de ${nome}?`)) {
      try {
        await api.put(`/api/utilizadores/${id}/desativar`, {});
        setUtilizadores(utilizadores.map(u =>
          u.id === id ? { ...u, ativo: false } : u
        ));
      } catch (err: any) {
        alert(err.message || 'Erro ao desativar utilizador.');
      }
    }
  };

  return (
    <div className="max-w-6xl mx-auto space-y-6">
      <div className="flex justify-between items-center">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Gestão de Utilizadores</h1>
          <p className="text-sm text-slate-500">Adicione e remova acessos ao sistema.</p>
        </div>
        {!showForm && (
          <Button onClick={() => setShowForm(true)} className="flex items-center space-x-2">
            <UserPlus className="h-4 w-4" />
            <span>Novo Utilizador</span>
          </Button>
        )}
      </div>

      {showForm && (
        <div className="bg-white p-6 rounded-xl shadow-sm border border-slate-200">
          <h2 className="text-lg font-semibold mb-4 border-b border-slate-100 pb-2">Criar Novo Utilizador</h2>
          <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <Input
                label="Nome Completo"
                {...register('nome', { required: 'Nome é obrigatório' })}
                error={errors.nome?.message}
              />
              <Input
                label="E-mail"
                type="email"
                {...register('email', { required: 'E-mail é obrigatório' })}
                error={errors.email?.message}
              />
              <Select
                label="Perfil de Permissões"
                {...register('perfil', { required: 'Perfil é obrigatório' })}
                error={errors.perfil?.message}
              >
                <option value="">Selecione um perfil...</option>
                <option value="staff">Staff Administrativo</option>
                <option value="treinador">Treinador</option>
              </Select>
              <Input
                label="Palavra-passe Temporária"
                type="password"
                {...register('password', { required: 'Palavra-passe é obrigatória' })}
                error={errors.password?.message}
              />
            </div>
            <div className="flex space-x-3 pt-4">
              <Button type="submit">Criar Conta</Button>
              <Button type="button" variant="secondary" onClick={() => { reset(); setShowForm(false); }}>
                Cancelar
              </Button>
            </div>
          </form>
        </div>
      )}

      <div className="bg-white rounded-xl shadow-sm border border-slate-200 overflow-hidden">
        {loading ? (
          <div className="px-6 py-8 text-center text-slate-500">A carregar utilizadores...</div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm whitespace-nowrap">
              <thead className="bg-slate-50 border-b border-slate-200 text-slate-500">
                <tr>
                  <th className="px-6 py-3 font-medium">Nome</th>
                  <th className="px-6 py-3 font-medium">E-mail</th>
                  <th className="px-6 py-3 font-medium">Perfil</th>
                  <th className="px-6 py-3 font-medium">Estado</th>
                  <th className="px-6 py-3 font-medium text-right">Ações</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {utilizadores.map(u => (
                  <tr key={u.id} className="hover:bg-slate-50">
                    <td className="px-6 py-4 font-medium text-slate-800">{u.nome}</td>
                    <td className="px-6 py-4 text-slate-500">{u.email}</td>
                    <td className="px-6 py-4 capitalize text-slate-500">{u.perfil}</td>
                    <td className="px-6 py-4">
                      <Badge variant={u.ativo ? 'success' : 'danger'}>
                        {u.ativo ? 'Ativo' : 'Inativo'}
                      </Badge>
                    </td>
                    <td className="px-6 py-4 text-right">
                      {u.ativo && u.id !== user.id && u.perfil !== 'diretor' && (
                        <Button
                          variant="danger"
                          size="sm"
                          onClick={() => desativar(u.id, u.nome)}
                          className="flex items-center space-x-1 ml-auto"
                        >
                          <UserX className="h-3 w-3" />
                          <span>Desativar</span>
                        </Button>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
};