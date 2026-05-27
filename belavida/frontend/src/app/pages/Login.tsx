import React from 'react';
import { useNavigate, Navigate } from 'react-router';
import { useForm } from 'react-hook-form';
import { useAppContext } from '../store';
import { Button, Input } from '../components/ui';
import { ShieldAlert } from 'lucide-react';
import { supabase } from '../../lib/supabase';

export const Login = () => {
  const { user, setUser } = useAppContext();
  const navigate = useNavigate();
  const [errorMsg, setErrorMsg] = React.useState('');
  const [loading, setLoading] = React.useState(false);
  const { register, handleSubmit, formState: { errors } } = useForm<{email: string, password: string}>();

  if (user) {
    return <Navigate to="/dashboard" replace />;
  }

  const onSubmit = async (data: {email: string, password: string}) => {
    try {
      setLoading(true);
      setErrorMsg('');

      const { data: authData, error } = await supabase.auth.signInWithPassword({
        email: data.email,
        password: data.password,
      });

      if (error) throw error;

      // Buscar o perfil do utilizador na tabela utilizadores
      const { data: utilizador, error: perfErr } = await supabase
        .from('utilizadores')
        .select('*')
        .eq('id', authData.user.id)
        .single();

      if (perfErr) throw perfErr;

      setUser(utilizador);
      navigate('/dashboard');
    } catch (err: any) {
      setErrorMsg('E-mail ou palavra-passe incorretos.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-slate-50 flex items-center justify-center p-4">
      <div className="max-w-md w-full bg-white rounded-xl shadow-lg overflow-hidden border border-slate-100">
        <div className="bg-emerald-700 h-2 w-full"></div>
        <div className="p-8">
          <div className="text-center mb-8">
            <h1 className="text-3xl font-extrabold text-slate-900 tracking-tight">Clube BelaVida</h1>
            <p className="text-slate-500 mt-2">Portal de Gestão Interna</p>
          </div>
          {errorMsg && (
            <div className="mb-4 bg-red-50 text-red-700 p-3 rounded-md flex items-center space-x-2 text-sm">
              <ShieldAlert className="h-4 w-4 shrink-0" />
              <span>{errorMsg}</span>
            </div>
          )}
          <form onSubmit={handleSubmit(onSubmit)} className="space-y-5">
            <Input
              label="Endereço de E-mail"
              placeholder="ex: director@belavida.pt"
              {...register('email', { required: 'E-mail é obrigatório' })}
              error={errors.email?.message}
            />
            <Input
              label="Palavra-passe"
              type="password"
              placeholder="••••••••"
              {...register('password', { required: 'Palavra-passe é obrigatória' })}
              error={errors.password?.message}
            />
            <Button type="submit" className="w-full" size="lg" disabled={loading}>
              {loading ? 'A entrar...' : 'Entrar'}
            </Button>
          </form>
          <div className="mt-8 pt-6 border-t border-slate-100">
            <h3 className="text-xs font-semibold text-slate-400 uppercase tracking-wider mb-3">Contas de Teste disponíveis</h3>
            <ul className="text-sm space-y-2 text-slate-600">
              <li><strong className="text-slate-800">Diretor:</strong> director@belavida.pt</li>
              <li><strong className="text-slate-800">Staff:</strong> staff@belavida.pt</li>
              <li><strong className="text-slate-800">Treinador:</strong> coach@belavida.pt</li>
            </ul>
            <p className="text-xs text-slate-400 mt-3">(Password: belavida123)</p>
          </div>
        </div>
      </div>
    </div>
  );
};