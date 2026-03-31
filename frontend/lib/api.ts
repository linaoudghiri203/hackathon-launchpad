import axios from 'axios';

const API_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000';

const api = axios.create({
  baseURL: API_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

export const getItems = async () => {
  const response = await api.get('/items');
  return response.data;
};

export const createItem = async (title: string) => {
  const response = await api.post('/items', { title });
  return response.data;
};

export default api;
