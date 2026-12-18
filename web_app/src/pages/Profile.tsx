import React, { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Edit2, LogOut, ShieldCheck, FileText, Clock, TrendingUp } from 'lucide-react';
import { supabase } from '../lib/supabase';
import { useAuth } from '../contexts/AuthContext';
import './Profile.css';

interface UserData {
  id: string;
  name: string;
  trust_score: number;
  badges: string[];
}

interface Analysis {
  id: string;
  title: string;
  type: string;
  content: string;
  ai_score: number | null;
  community_score: number | null;
  created_at: string;
  trust_score?: number;
}

const Profile: React.FC = () => {
  const { user, signOut } = useAuth();
  const navigate = useNavigate();
  const [userData, setUserData] = useState<UserData | null>(null);
  const [analyses, setAnalyses] = useState<Analysis[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [isEditing, setIsEditing] = useState(false);
  const [newName, setNewName] = useState('');
  const [isSaving, setIsSaving] = useState(false);

  useEffect(() => {
    loadUserData();
  }, [user]);

  const loadUserData = async () => {
    if (!user) return;
    
    setIsLoading(true);
    try {
      // Kullanıcı bilgilerini çek
      let { data: userResponse, error: userError } = await supabase
        .from('users')
        .select('id, name, trust_score, badges')
        .eq('id', user.id)
        .single();

      // Eğer kullanıcı yoksa oluştur
      if (userError && userError.code === 'PGRST116') {
        const { data: newUser, error: insertError } = await supabase
          .from('users')
          .insert({
            id: user.id,
            name: user.email?.split('@')[0] || 'Kullanıcı',
            trust_score: 0,
            badges: [],
          })
          .select()
          .single();

        if (insertError) throw insertError;
        userResponse = newUser;
      } else if (userError) {
        throw userError;
      }

      // Kullanıcının analizlerini çek
      const { data: analysesResponse, error: analysesError } = await supabase
        .from('analyses')
        .select('id, title, type, content, ai_score, community_score, created_at')
        .eq('author_id', user.id)
        .order('created_at', { ascending: false });

      if (analysesError) throw analysesError;

      if (!userResponse) {
        throw new Error('Kullanıcı bulunamadı');
      }

      setUserData(userResponse as UserData);
      setAnalyses((analysesResponse as Analysis[]) || []);
      setNewName(userResponse.name);
    } catch (err: any) {
      console.error('Profil yüklenemedi:', err);
      console.error('Hata detayı:', JSON.stringify(err, null, 2));
      // Kullanıcı yoksa ve oluşturulamadıysa, boş profil göster
      if (err.code === 'PGRST116' || err.message?.includes('PGRST116')) {
        setUserData({
          id: user.id,
          name: user.email?.split('@')[0] || 'Kullanıcı',
          trust_score: 0,
          badges: [],
        });
      }
    } finally {
      setIsLoading(false);
    }
  };

  const canChangeName = () => {
    // 30 gün kontrolünü kaldırdık, her zaman değiştirilebilir
    return true;
  };

  const daysUntilNameChange = () => {
    return 0;
  };

  const handleSaveProfile = async () => {
    if (!user || !userData) return;

    const trimmedName = newName.trim();
    
    if (!trimmedName) {
      alert('Kullanıcı adı boş olamaz');
      return;
    }

    if (trimmedName.length < 3) {
      alert('Kullanıcı adı en az 3 karakter olmalı');
      return;
    }

    if (trimmedName.length > 30) {
      alert('Kullanıcı adı en fazla 30 karakter olabilir');
      return;
    }

    // İsim değişmişse 30 gün kontrolü
    if (trimmedName !== userData.name && !canChangeName()) {
      alert(`İsminizi ${daysUntilNameChange()} gün sonra değiştirebilirsiniz`);
      return;
    }

    setIsSaving(true);
    try {
      const { error } = await supabase
        .from('users')
        .update({ name: trimmedName })
        .eq('id', user.id);

      if (error) throw error;

      alert('Profil başarıyla güncellendi');
      setIsEditing(false);
      loadUserData();
    } catch (err: any) {
      alert(`Hata: ${err.message}`);
    } finally {
      setIsSaving(false);
    }
  };

  const handleSignOut = async () => {
    if (confirm('Çıkış yapmak istediğinize emin misiniz?')) {
      await signOut();
      navigate('/login');
    }
  };

  const getTimeAgo = (dateString: string) => {
    const date = new Date(dateString);
    const now = new Date();
    const diffInHours = (now.getTime() - date.getTime()) / 36e5;

    if (diffInHours < 0) return 'Şimdi';
    if (diffInHours < 1) {
      const mins = Math.round(diffInHours * 60);
      return mins <= 1 ? 'Şimdi' : `${mins} dakika önce`;
    }
    if (diffInHours < 24) return `${Math.round(diffInHours)} saat önce`;
    return `${Math.round(diffInHours / 24)} gün önce`;
  };

  const getTypeLabel = (type: string) => {
    const map: Record<string, string> = {
      'pre-match': 'Maç Öncesi',
      'post-match': 'Maç Sonu',
      'player': 'Oyuncu',
    };
    return map[type] || type;
  };

  const extractExcerpt = (content: string) => {
    if (!content) return '';
    const text = content.replace(/!\[.*?\]\(.*?\)/g, '').replace(/\n/g, ' ').trim();
    return text.length > 100 ? text.substring(0, 100) + '...' : text;
  };

  const getAvatarColor = (name: string) => {
    const colors = ['#10B981', '#3B82F6', '#8B5CF6', '#F59E0B', '#EF4444', '#06B6D4'];
    let hash = 0;
    for (let i = 0; i < name.length; i++) hash = name.charCodeAt(i) + ((hash << 5) - hash);
    return colors[Math.abs(hash) % colors.length];
  };

  if (isLoading) {
    return (
      <div className="profile-container">
        <div className="loading-state">Yükleniyor...</div>
      </div>
    );
  }

  if (!userData) {
    return (
      <div className="profile-container">
        <div className="error-state">Profil yüklenemedi</div>
      </div>
    );
  }

  const avatarColor = getAvatarColor(userData.name);

  return (
    <div className="profile-container">
      {/* Profile Header Card */}
      <div className="profile-header-card card">
        <div className="profile-header-content">
          <div className="profile-avatar-section">
            <div className="profile-avatar-large" style={{ backgroundColor: avatarColor }}>
              {userData.name.substring(0, 2).toUpperCase()}
            </div>
            <div className="profile-info">
              {isEditing ? (
                <div className="edit-name-section">
                  <input
                    type="text"
                    className="name-input"
                    value={newName}
                    onChange={(e) => setNewName(e.target.value)}
                    placeholder="Kullanıcı adı"
                    maxLength={30}
                    disabled={!canChangeName()}
                  />
                  {!canChangeName() && (
                    <p className="warning-text">
                      ⚠️ İsim değiştirme sınırına ulaştınız
                    </p>
                  )}
                  <div className="edit-actions">
                    <button 
                      className="btn-secondary" 
                      onClick={() => {
                        setIsEditing(false);
                        setNewName(userData.name);
                      }}
                      disabled={isSaving}
                    >
                      İptal
                    </button>
                    <button 
                      className="btn-primary" 
                      onClick={handleSaveProfile}
                      disabled={isSaving}
                    >
                      {isSaving ? 'Kaydediliyor...' : 'Kaydet'}
                    </button>
                  </div>
                </div>
              ) : (
                <>
                  <h1 className="profile-name">{userData.name}</h1>
                  {userData.badges && userData.badges.length > 0 && (
                    <span className="user-badge">{userData.badges[0]}</span>
                  )}
                </>
              )}
            </div>
          </div>

          <div className="profile-actions">
            {!isEditing && (
              <button className="btn-icon" onClick={() => setIsEditing(true)} title="Profili Düzenle">
                <Edit2 size={18} />
              </button>
            )}
            <button className="btn-icon btn-danger" onClick={handleSignOut} title="Çıkış Yap">
              <LogOut size={18} />
            </button>
          </div>
        </div>

        {/* Stats */}
        <div className="profile-stats">
          <div className="stat-item">
            <ShieldCheck size={24} className="stat-icon" />
            <div className="stat-content">
              <span className="stat-value">{userData.trust_score.toFixed(0)}</span>
              <span className="stat-label">Güven Skoru</span>
            </div>
          </div>
          <div className="stat-divider" />
          <div className="stat-item">
            <FileText size={24} className="stat-icon" />
            <div className="stat-content">
              <span className="stat-value">{analyses.length}</span>
              <span className="stat-label">Analiz</span>
            </div>
          </div>
        </div>

        {/* Info Box - Kaldırıldı */}
      </div>

      {/* Analyses Section */}
      <div className="profile-analyses-section">
        <h2 className="section-title">
          <FileText size={20} />
          Analizlerim
        </h2>

        {analyses.length === 0 ? (
          <div className="empty-state">
            <div className="empty-icon">⚽</div>
            <h3>Henüz analiz paylaşmadınız</h3>
            <p>İlk analizinizi oluşturun</p>
            <button className="btn-primary" onClick={() => navigate('/create-analysis')}>
              Analiz Oluştur
            </button>
          </div>
        ) : (
          <div className="analyses-list">
            {analyses.map((analysis) => {
              let postTrustScore = 50;
              if (analysis.ai_score !== null && analysis.community_score !== null) {
                postTrustScore = (analysis.ai_score + (analysis.community_score * 10)) / 2;
              } else if (analysis.ai_score !== null) {
                postTrustScore = analysis.ai_score;
              } else if (analysis.community_score !== null) {
                postTrustScore = analysis.community_score * 10;
              }

              return (
                <article
                  key={analysis.id}
                  className="analysis-item card"
                  onClick={() => navigate(`/analysis/${analysis.id}`)}
                >
                  <div className="analysis-item-header">
                    <span className={`type-tag type-${analysis.type}`}>
                      {getTypeLabel(analysis.type)}
                    </span>
                    <span className="time-ago">
                      <Clock size={12} />
                      {getTimeAgo(analysis.created_at)}
                    </span>
                  </div>

                  <h3 className="analysis-item-title">{analysis.title || 'Başlıksız Analiz'}</h3>
                  
                  {analysis.content && (
                    <p className="analysis-item-excerpt">{extractExcerpt(analysis.content)}</p>
                  )}

                  <div className="analysis-item-scores">
                    {analysis.ai_score !== null && (
                      <span className="score-badge score-ai">
                        AI: %{analysis.ai_score}
                      </span>
                    )}
                    {analysis.community_score !== null && (
                      <span className="score-badge score-community">
                        <TrendingUp size={12} />
                        {analysis.community_score.toFixed(1)}
                      </span>
                    )}
                    <span className={`score-badge score-trust ${postTrustScore >= 75 ? "trust-high" : "trust-low"}`}>
                      <ShieldCheck size={12} />
                      Güven: {Math.round(postTrustScore)}
                    </span>
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
};

export default Profile;
