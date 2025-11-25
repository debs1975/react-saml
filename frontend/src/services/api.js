/**
 * API service for backend communication.
 */
import axios from 'axios';

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'https://localhost:8000';

// Create axios instance
const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
  withCredentials: true,
});

// Request interceptor to add auth token
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('auth_token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

// Response interceptor to handle errors
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Token expired or invalid
      localStorage.removeItem('auth_token');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

// API methods
export const apiService = {
  // Auth endpoints
  getUser: () => api.get('/api/user'),
  getProtected: () => api.get('/api/protected'),
  
  // SAML endpoints
  getSamlMetadata: () => api.get('/saml/metadata'),
  initiateSamlLogin: () => {
    window.location.href = `${API_BASE_URL}/saml/login`;
  },
  initiateSamlLogout: () => {
    window.location.href = `${API_BASE_URL}/saml/logout`;
  },
};

export default api;
