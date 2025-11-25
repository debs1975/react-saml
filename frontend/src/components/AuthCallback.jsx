/**
 * Authentication callback component.
 * Handles the redirect from backend after SAML authentication.
 */
import React, { useEffect, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

const AuthCallback = () => {
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();
  const { setToken } = useAuth();
  const [status, setStatus] = useState('Processing...');

  useEffect(() => {
    console.log('AuthCallback mounted');
    const token = searchParams.get('token');
    console.log('Token from URL:', token ? 'Present' : 'Missing');
    
    if (token) {
      setStatus('✓ Authentication successful! Redirecting...');
      console.log('Saving token to localStorage');
      setToken(token);
      setTimeout(() => {
        console.log('Navigating to /profile');
        navigate('/profile');
      }, 1500);
    } else {
      setStatus('✗ No authentication token found. Redirecting to login...');
      setTimeout(() => {
        navigate('/login');
      }, 2000);
    }
  }, [searchParams, setToken, navigate]);

  console.log('AuthCallback rendering, status:', status);

  return (
    <div style={{ 
      display: 'flex', 
      alignItems: 'center', 
      justifyContent: 'center', 
      minHeight: '100vh',
      backgroundColor: '#f5f5f5'
    }}>
      <div style={{ 
        textAlign: 'center',
        padding: '40px',
        backgroundColor: 'white',
        borderRadius: '8px',
        boxShadow: '0 2px 8px rgba(0,0,0,0.1)',
        maxWidth: '500px'
      }}>
        <div style={{ fontSize: '48px', marginBottom: '20px' }}>
          {status.includes('✓') ? '✓' : status.includes('✗') ? '✗' : '⏳'}
        </div>
        <h2>SAML Authentication</h2>
        <p style={{ fontSize: '16px', color: '#666', marginTop: '20px' }}>{status}</p>
        <p style={{ fontSize: '12px', color: '#999', marginTop: '10px' }}>
          If this page doesn't redirect, <a href="/profile" style={{ color: '#0066cc' }}>click here</a>
        </p>
      </div>
    </div>
  );
};

export default AuthCallback;
