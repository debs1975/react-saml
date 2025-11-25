/**
 * User profile component.
 * Displays authenticated user information from SAML attributes.
 */
import React, { useState, useEffect } from 'react';
import { useAuth } from '../context/AuthContext';
import LogoutButton from './LogoutButton';
import { apiService } from '../services/api';

const UserProfile = () => {
  const { user, isLoading } = useAuth();
  const [protectedData, setProtectedData] = useState(null);
  const [userData, setUserData] = useState(null);

  useEffect(() => {
    loadProtectedData();
    loadUserData();
  }, []);

  const loadUserData = async () => {
    try {
      const response = await apiService.getUser();
      setUserData(response.data);
    } catch (error) {
      console.error('Failed to load user data:', error);
    }
  };

  const loadProtectedData = async () => {
    try {
      const response = await apiService.getProtected();
      setProtectedData(response.data);
    } catch (error) {
      console.error('Failed to load protected data:', error);
    }
  };

  if (isLoading) {
    return (
      <div style={{ padding: '20px', textAlign: 'center' }}>
        <h2>Loading...</h2>
      </div>
    );
  }

  const displayUser = userData || user;

  return (
    <div style={{ padding: '20px', maxWidth: '800px', margin: '0 auto' }}>
      <div style={{ 
        display: 'flex', 
        justifyContent: 'space-between', 
        alignItems: 'center',
        marginBottom: '30px'
      }}>
        <h1>✓ Successfully Logged In</h1>
        <LogoutButton />
      </div>

      <div style={{ 
        padding: '20px', 
        border: '1px solid #4CAF50', 
        borderRadius: '8px',
        marginBottom: '20px',
        backgroundColor: '#f1f8f4'
      }}>
        <h2>User Information</h2>
        <table style={{ width: '100%', marginTop: '20px' }}>
          <tbody>
            <tr>
              <td style={{ padding: '8px', fontWeight: 'bold', width: '150px' }}>Name:</td>
              <td style={{ padding: '8px' }}>{displayUser?.name || 'N/A'}</td>
            </tr>
            <tr>
              <td style={{ padding: '8px', fontWeight: 'bold' }}>Email:</td>
              <td style={{ padding: '8px' }}>{displayUser?.email || 'N/A'}</td>
            </tr>
            <tr>
              <td style={{ padding: '8px', fontWeight: 'bold' }}>NameID:</td>
              <td style={{ padding: '8px' }}>{displayUser?.nameid || 'N/A'}</td>
            </tr>
            <tr>
              <td style={{ padding: '8px', fontWeight: 'bold' }}>Authentication:</td>
              <td style={{ padding: '8px' }}><span style={{ color: '#4CAF50', fontWeight: 'bold' }}>✓ SAML SSO</span></td>
            </tr>
          </tbody>
        </table>
      </div>

      {displayUser?.attributes && Object.keys(displayUser.attributes).length > 0 && (
        <div style={{ 
          padding: '20px', 
          border: '1px solid #ddd', 
          borderRadius: '8px',
          marginBottom: '20px'
        }}>
          <h2>SAML Attributes</h2>
          <pre style={{ 
            backgroundColor: '#f5f5f5', 
            padding: '15px', 
            borderRadius: '4px',
            overflow: 'auto',
            fontSize: '12px',
            maxHeight: '400px'
          }}>
            {JSON.stringify(displayUser.attributes, null, 2)}
          </pre>
        </div>
      )}

      {protectedData && (
        <div style={{ 
          padding: '20px', 
          border: '1px solid #ddd', 
          borderRadius: '8px',
          backgroundColor: '#f0f8ff'
        }}>
          <h2>Protected Resource</h2>
          <p><strong>Message:</strong> {protectedData.message}</p>
          <p><strong>User:</strong> {protectedData.user}</p>
          <p><strong>Data:</strong> {protectedData.data}</p>
        </div>
      )}
    </div>
  );
};

export default UserProfile;
