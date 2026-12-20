import React, { createContext, useContext, useState } from 'react';
import api from '../services/api';

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
  const [admin, setAdmin] = useState(() => {
    try {
      const storedUser = localStorage.getItem('chattrix_admin_user');
      const token = localStorage.getItem('chattrix_admin_token');
      if (storedUser && token) {
        return JSON.parse(storedUser);
      }
    } catch (err) {
      console.error('Failed to parse stored admin session:', err);
      localStorage.removeItem('chattrix_admin_user');
    }
    return null;
  });
  const [loading] = useState(false);

  const login = async (email, password) => {
    const res = await api.post('/admin/login', { email, password });
    if (res.success && res.data) {
      localStorage.setItem('chattrix_admin_token', res.data.token);
      localStorage.setItem('chattrix_admin_user', JSON.stringify(res.data.admin));
      setAdmin(res.data.admin);
      return res.data.admin;
    }
    throw new Error(res.message || 'Login failed');
  };

  const logout = () => {
    localStorage.removeItem('chattrix_admin_token');
    localStorage.removeItem('chattrix_admin_user');
    setAdmin(null);
  };

  return (
    <AuthContext.Provider value={{ admin, login, logout, loading, isAuthenticated: !!admin }}>
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => useContext(AuthContext);
