import { supabase } from './supabase';

const API_URL = import.meta.env.VITE_API_URL;

const getAuthHeader = async (): Promise<Record<string, string>> => {
  const { data: { session } } = await supabase.auth.getSession();
  
  console.log("Sessão atual:", session ? "Existe" : "NULA", session?.access_token);

  if (session?.access_token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${session.access_token}`
    };
  }
  return { 'Content-Type': 'application/json' };
};

export const api = {
  get: async (path: string) => {
    const headers = await getAuthHeader();
    const response = await fetch(`${API_URL}${path}`, { headers });
    if (!response.ok) throw new Error(await response.text());
    return response.json();
  },

  post: async (path: string, body: unknown) => {
    const headers = await getAuthHeader();
    const response = await fetch(`${API_URL}${path}`, {
      method: 'POST',
      headers,
      body: JSON.stringify(body),
    });
    if (!response.ok) throw new Error(await response.text());
    const text = await response.text();
    try {
      return JSON.parse(text);
    } catch {
      return text;
    }
  },

  put: async (path: string, body: unknown) => {
    const headers = await getAuthHeader();
    const response = await fetch(`${API_URL}${path}`, {
      method: 'PUT',
      headers,
      body: JSON.stringify(body),
    });
    if (!response.ok) throw new Error(await response.text());
    const text = await response.text();
    try {
      return JSON.parse(text);
    } catch {
      return text;
    }
  },

  delete: async (path: string) => {
    const headers = await getAuthHeader();
    const response = await fetch(`${API_URL}${path}`, {
      method: 'DELETE',
      headers,
    });
    if (!response.ok) throw new Error(await response.text());
    const text = await response.text();
    try {
      return JSON.parse(text);
    } catch {
      return text;
    }
  },
};