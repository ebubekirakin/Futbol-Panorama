import React, { useEffect, useState } from 'react';
import { Trophy, ShieldCheck } from 'lucide-react';
import { supabase } from '../lib/supabase';
import './Leaderboard.css';

interface LeaderUser {
  id: string;
  name: string;
  trust_score: number;
  badges: string[];
  analysis_count?: number;
}

const Leaderboard: React.FC = () => {
  const [users, setUsers] = useState<LeaderUser[]>([]);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    const fetchLeaderboard = async () => {
      try {
        const { data, error } = await supabase
          .from('users')
          .select('id, name, trust_score, badges')
          .order('trust_score', { ascending: false })
          .limit(20);

        if (error) throw error;
        setUsers((data as LeaderUser[]) || []);
      } catch (err) {
        console.error('Lider tablosu alınamadı:', err);
      } finally {
        setIsLoading(false);
      }
    };
    fetchLeaderboard();
  }, []);

  const getMedalColor = (index: number) => {
    if (index === 0) return '#F59E0B'; // Altın
    if (index === 1) return '#94A3B8'; // Gümüş
    if (index === 2) return '#CD7C2F'; // Bronz
    return 'var(--text-muted)';
  };

  const getRankIcon = (index: number) => {
    if (index < 3) return <Trophy size={18} style={{ color: getMedalColor(index) }} />;
    return <span className="rank-number">{index + 1}</span>;
  };

  const getAvatarColor = (name: string) => {
    const colors = ['#10B981', '#3B82F6', '#8B5CF6', '#F59E0B', '#EF4444', '#06B6D4'];
    let hash = 0;
    for (let i = 0; i < name.length; i++) hash = name.charCodeAt(i) + ((hash << 5) - hash);
    return colors[Math.abs(hash) % colors.length];
  };

  return (
    <div className="leaderboard-container">
      <div className="leaderboard-header">
        <div className="leaderboard-title">
          <Trophy size={26} className="header-icon" />
          <div>
            <h1>Lider Tablosu</h1>
            <p>En güvenilir analistler</p>
          </div>
        </div>
      </div>

      {isLoading ? (
        <div className="lb-loading">
          {[1, 2, 3, 4, 5].map(i => (
            <div key={i} className="lb-skeleton" />
          ))}
        </div>
      ) : users.length === 0 ? (
        <div className="lb-empty">
          <p>Henüz sıralamada kullanıcı yok.</p>
        </div>
      ) : (
        <div className="lb-list">
          {users.map((user, index) => (
            <div key={user.id} className={`lb-row card ${index < 3 ? 'top-three' : ''}`}>
              <div className="lb-rank">
                {getRankIcon(index)}
              </div>

              <div className="lb-avatar" style={{ backgroundColor: getAvatarColor(user.name) }}>
                {user.name.substring(0, 2).toUpperCase()}
              </div>

              <div className="lb-user-info">
                <span className="lb-name">{user.name}</span>
                <div className="lb-badges">
                  {user.badges?.map((badge, i) => (
                    <span key={i} className="user-badge">{badge}</span>
                  ))}
                </div>
              </div>

              <div className="lb-score-group">
                <div className="lb-score-item">
                  <ShieldCheck size={15} className="icon-green" />
                  <span className="lb-score-label">Güven Skoru</span>
                  <strong className="lb-score-value">{user.trust_score}</strong>
                </div>
              </div>

              {index < 3 && (
                <div className="medal-glow" style={{ '--glow-color': getMedalColor(index) } as React.CSSProperties} />
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  );
};

export default Leaderboard;
