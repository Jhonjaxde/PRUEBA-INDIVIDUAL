import axios from 'axios';

// Las peticiones irán a través del proxy en Nginx
// Nginx redirigirá /app-books/* a proxy:8080/app-books/*
const apiClient = axios.create({
  baseURL: '/',
  headers: {
    'Content-Type': 'application/json',
  },
  withCredentials: false
});

export default apiClient;
