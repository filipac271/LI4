// Página de gestão de escalões — implementada mas desativada.
// Os escalões são geridos diretamente no Supabase (dados de configuração).
// Para reativar: descomentar o código abaixo, adicionar a rota em routes.tsx
// e o item de navegação em Layout.tsx.

// import React from 'react';
// import { Navigate } from 'react-router';
// import { useForm } from 'react-hook-form';
// import { useAppContext } from '../store';
// import { Button, Input } from '../components/ui';
// import { EscalaoBadge } from '../components/EscalaoBadge';
// import { Pencil, Plus, X, Check } from 'lucide-react';
// import { api } from '../../lib/api';
// import { Escalao } from '../../lib/types';
//
// interface FormData {
//   nome: string;
//   descricao?: string;
// }
//
// export const EscaloesPage = () => {
//   const { user } = useAppContext();
//   const [escaloes, setEscaloes] = React.useState<Escalao[]>([]);
//   const [loading, setLoading] = React.useState(true);
//   const [showNew, setShowNew] = React.useState(false);
//   const [editandoId, setEditandoId] = React.useState<string | null>(null);
//
//   const { register: regNew, handleSubmit: handleNew, reset: resetNew, formState: { errors: errorsNew } } = useForm<FormData>();
//   const { register: regEdit, handleSubmit: handleEdit, reset: resetEdit, formState: { errors: errorsEdit } } = useForm<FormData>();
//
//   if (user?.perfil !== 'staff' && user?.perfil !== 'diretor') {
//     return <Navigate to="/dashboard" replace />;
//   }
//
//   React.useEffect(() => {
//     const carregar = async () => {
//       try {
//         const data = await api.get('/api/escaloes');
//         setEscaloes(data);
//       } catch (err) {
//         console.error('Erro ao carregar escalões:', err);
//       } finally {
//         setLoading(false);
//       }
//     };
//     carregar();
//   }, []);
//
//   const onCriar = async (data: FormData) => {
//     try {
//       const novo = await api.post('/api/escaloes', data);
//       setEscaloes([...escaloes, novo]);
//       resetNew();
//       setShowNew(false);
//     } catch (err: any) {
//       alert(err.message || 'Erro ao criar escalão.');
//     }
//   };
//
//   const iniciarEdicao = (e: Escalao) => {
//     setEditandoId(e.id);
//     resetEdit({ nome: e.nome, descricao: e.descricao ?? '' });
//   };
//
//   const onEditar = async (data: FormData) => {
//     if (!editandoId) return;
//     try {
//       const atualizado = await api.put(`/api/escaloes/${editandoId}`, data);
//       setEscaloes(escaloes.map(e => e.id === editandoId ? atualizado : e));
//       setEditandoId(null);
//     } catch (err: any) {
//       alert(err.message || 'Erro ao editar escalão.');
//     }
//   };
//
//   return (
//     <div className="max-w-4xl mx-auto space-y-6">
//       <div className="flex justify-between items-center">
//         <div>
//           <h1 className="text-2xl font-bold text-slate-900">Escalões</h1>
//           <p className="text-sm text-slate-500">Gerir as categorias competitivas do clube.</p>
//         </div>
//         {!showNew && (
//           <Button onClick={() => { setShowNew(true); setEditandoId(null); }} className="flex items-center space-x-2">
//             <Plus className="h-4 w-4" />
//             <span>Novo Escalão</span>
//           </Button>
//         )}
//       </div>
//
//       {showNew && (
//         <div className="bg-white p-6 rounded-xl shadow-sm border border-slate-200">
//           <h2 className="text-lg font-semibold mb-4 border-b border-slate-100 pb-2">Novo Escalão</h2>
//           <form onSubmit={handleNew(onCriar)} className="space-y-4">
//             <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
//               <Input
//                 label="Nome"
//                 placeholder="Ex: Juvenis"
//                 {...regNew('nome', { required: 'Nome é obrigatório' })}
//                 error={errorsNew.nome?.message}
//               />
//               <Input
//                 label="Descrição (opcional)"
//                 placeholder="Ex: Atletas entre 14 e 16 anos"
//                 {...regNew('descricao')}
//               />
//             </div>
//             <div className="flex space-x-3 pt-2">
//               <Button type="submit">Criar Escalão</Button>
//               <Button type="button" variant="secondary" onClick={() => { resetNew(); setShowNew(false); }}>
//                 Cancelar
//               </Button>
//             </div>
//           </form>
//         </div>
//       )}
//
//       {loading ? (
//         <div className="text-center text-slate-500 py-12">A carregar escalões...</div>
//       ) : escaloes.length === 0 ? (
//         <div className="bg-white rounded-xl shadow-sm border border-slate-200 py-16 text-center text-slate-400">
//           Nenhum escalão registado.
//         </div>
//       ) : (
//         <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
//           {escaloes.map(e => (
//             <div key={e.id} className="bg-white rounded-xl shadow-sm border border-slate-200 p-5 space-y-3">
//               {editandoId === e.id ? (
//                 <form onSubmit={handleEdit(onEditar)} className="space-y-3">
//                   <Input label="Nome" {...regEdit('nome', { required: 'Nome é obrigatório' })} error={errorsEdit.nome?.message} />
//                   <Input label="Descrição" {...regEdit('descricao')} />
//                   <div className="flex space-x-2 pt-1">
//                     <Button type="submit" size="sm" className="flex items-center space-x-1">
//                       <Check className="h-3 w-3" /><span>Guardar</span>
//                     </Button>
//                     <Button type="button" size="sm" variant="secondary" onClick={() => setEditandoId(null)} className="flex items-center space-x-1">
//                       <X className="h-3 w-3" /><span>Cancelar</span>
//                     </Button>
//                   </div>
//                 </form>
//               ) : (
//                 <>
//                   <div className="flex items-center justify-between">
//                     <EscalaoBadge nome={e.nome} />
//                     <button onClick={() => iniciarEdicao(e)} className="text-slate-400 hover:text-emerald-600 transition-colors p-1 rounded hover:bg-slate-100" title="Editar escalão">
//                       <Pencil className="h-4 w-4" />
//                     </button>
//                   </div>
//                   {e.descricao ? (
//                     <p className="text-sm text-slate-500">{e.descricao}</p>
//                   ) : (
//                     <p className="text-sm text-slate-300 italic">Sem descrição</p>
//                   )}
//                 </>
//               )}
//             </div>
//           ))}
//         </div>
//       )}
//     </div>
//   );
// };
