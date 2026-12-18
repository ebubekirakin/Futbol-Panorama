import React from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import { Activity, Trophy, Compass, PlusCircle, LogOut, User } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import './Navbar.css';

const Navbar: React.FC = () => {
  const { user, signOut } = useAuth();
  const navigate = useNavigate();

  const handleSignOut = async () => {
    await signOut();
    navigate('/login');
  };

  const displayName = user?.user_metadata?.name || user?.email?.split('@')[0] || 'Kullanıcı';
  const initials = displayName.substring(0, 2).toUpperCase();

  return (
    <nav className="navbar">
      <div className="navbar-container-aligned">
        {/* Logo */}
        <NavLink to="/" className="navbar-logo">
          <Activity className="logo-icon" size={22} />
          <span>Futbol Panorama</span>
        </NavLink>

        {/* Orta Linkler */}
        <div className="navbar-links">
          <NavLink to="/" end className={({ isActive }) => `nav-link ${isActive ? 'active' : ''}`}>
            <Compass size={17} />
            Keşfet
          </NavLink>
          <NavLink to="/leaderboard" className={({ isActive }) => `nav-link ${isActive ? 'active' : ''}`}>
            <Trophy size={17} />
            Lider Tablosu
          </NavLink>
          <NavLink to="/profile" className={({ isActive }) => `nav-link ${isActive ? 'active' : ''}`}>
            <User size={17} />
            Profil
          </NavLink>
        </div>

        {/* Sağ Alan */}
        <div className="navbar-actions">
          <NavLink to="/create-analysis" className="btn-new-analysis">
            <PlusCircle size={17} />
            Analiz Yaz
          </NavLink>

          <div className="user-chip">
            <div className="user-avatar">{initials}</div>
            <span className="user-display-name">{displayName}</span>
          </div>

          <button onClick={handleSignOut} className="signout-btn" title="Çıkış Yap">
            <LogOut size={18} />
          </button>
        </div>
      </div>
    </nav>
  );
};

export default Navbar;
