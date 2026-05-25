import React from 'react';
import { RouterProvider } from 'react-router';
import { router } from './routes';
import { AppProvider } from './store';

class ErrorBoundary extends React.Component<
  { children: React.ReactNode },
  { error: Error | null }
> {
  state = { error: null };

  static getDerivedStateFromError(error: Error) {
    return { error };
  }

  render() {
    if (this.state.error) {
      return (
        <div className="flex items-center justify-center h-screen text-center p-8">
          <div>
            <h1 className="text-xl font-bold text-slate-800 mb-2">Ocorreu um erro inesperado.</h1>
            <p className="text-slate-500 text-sm mb-4">Recarregue a página para continuar.</p>
            <button
              className="px-4 py-2 bg-slate-800 text-white rounded-md text-sm hover:bg-slate-700"
              onClick={() => window.location.reload()}
            >
              Recarregar
            </button>
          </div>
        </div>
      );
    }
    return this.props.children;
  }
}

export default function App() {
  return (
    <ErrorBoundary>
      <AppProvider>
        <RouterProvider router={router} />
      </AppProvider>
    </ErrorBoundary>
  );
}
