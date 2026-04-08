const API_URL = import.meta.env.VITE_API_URL;

export const api = {
  get: async (path: string) => {
    const response = await fetch(`${API_URL}${path}`);
    if (!response.ok) throw new Error(await response.text());
    return response.json();
  },

  post: async (path: string, body: unknown) => {
    const response = await fetch(`${API_URL}${path}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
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
    const response = await fetch(`${API_URL}${path}`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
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
    const response = await fetch(`${API_URL}${path}`, {
      method: 'DELETE',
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