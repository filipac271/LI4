import React, { createContext, useContext, useState, useEffect, ReactNode } from 'react';
import { supabase } from '../lib/supabase';

export type Role = 'diretor' | 'staff' | 'treinador';

export interface User {
  id: string;
  nome: string;
  email: string;
  perfil: Role;
  ativo: boolean;
}

interface AppContextType {
  user: User | null;
  setUser: (user: User | null) => void;
  logout: () => void;
}

const AppContext = createContext<AppContextType | undefined>(undefined);

export const AppProvider = ({ children }: { children: ReactNode }) => {
  const [currentUser, setCurrentUser] = useState<User | null>(null);

  // Restaurar sessão ao recarregar a página
  useEffect(() => {
    supabase.auth.getSession().then(async ({ data: { session } }) => {
      if (session) {
        const { data: utilizador } = await supabase
          .from('utilizadores')
          .select('*')
          .eq('id', session.user.id)
          .single();
        if (utilizador) setCurrentUser(utilizador);
      }
    });
  }, []);

  const logout = async () => {
    await supabase.auth.signOut();
    setCurrentUser(null);
  };

  return (
    <AppContext.Provider value={{
      user: currentUser,
      setUser: setCurrentUser,
      logout,
    }}>
      {children}
    </AppContext.Provider>
  );
};

export const useAppContext = () => {
  const context = useContext(AppContext);
  if (!context) throw new Error("useAppContext must be used within AppProvider");
  return context;
};