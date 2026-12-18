import React, { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ShieldCheck, TrendingUp, MessageCircle, Clock, Star, PlusCircle } from 'lucide-react';
import { getAnalyses } from '../lib/api';
import './Home.css';

interface Analysis {
  id: string;
  author_id: string;
  type: string;
  title?: string;
  content: string;
  ai_score: number | null;
  community_score: number | null;
  created_at: string;
  trust_score?: number;
  users?: {
    name: string;
    trust_score: number;
    badges: string[];
  };
}

type SortMode = 'newest' | 'best';

const ExcerptText: React.FC<{ content: string }> = ({ content }) => {
  const [expanded, setExpanded] = useState(false);
  
  if (!content) return null;
  const text = content.replace(/!\[.*?\]\(.*?\)/g, '').replace(/\n/g, ' ').trim();
  const isLong = text.length > 130;
  
  return (
    <p 
      className={`analysis-excerpt ${expanded ? 'expanded' : ''}`}
      onClick={(e) => {
        if (isLong) {
          e.stopPropagation();
          setExpanded(!expanded);
        }
      }}
    >
      {expanded ? text : (isLong ? text.substring(0, 130) + '...' : text)}
      {isLong && !expanded && <span className="read-more"> Devamını Oku</span>}
      {isLong && expanded && <span className="read-more"> Daralt</span>}
    </p>
  );
};

const Home: React.FC = () => {
  const navigate = useNavigate();
  const [analyses, setAnalyses] = useState<Analysis[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [sortMode, setSortMode] = useState<SortMode>('newest');

  const fetchAnalyses = async (mode: SortMode) => {
    setIsLoading(true);
    try {
      const data = await getAnalyses(mode);
      setAnalyses((data as unknown as Analysis[]) || []);
    } catch (err) {
      console.error('Analizler alınamadı:', err);
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => {
    fetchAnalyses(sortMode);
  }, [sortMode]);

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

  const getAvatarColor = (name: string) => {
    const colors = ['#10B981', '#3B82F6', '#8B5CF6', '#F59E0B', '#EF4444', '#06B6D4'];
    let hash = 0;
    for (let i = 0; i < name.length; i++) hash = name.charCodeAt(i) + ((hash << 5) - hash);
    return colors[Math.abs(hash) % colors.length];
  };

  return (
    <div className="home-container">
      {/* Feed Bölümü */}
      <section className="feed-section">
        <div className="feed-header">
          <div className="feed-title-row">
            <h2>Analizler</h2>
            <span className="analysis-count">{analyses.length} analiz</span>
          </div>
          <div className="filter-tabs">
            <button
              className={sortMode === 'newest' ? 'active' : ''}
              onClick={() => setSortMode('newest')}
            >
              <Clock size={15} />
              En Yeniler
            </button>
            <button
              className={sortMode === 'best' ? 'active' : ''}
              onClick={() => setSortMode('best')}
            >
              <Star size={15} />
              En İyiler
            </button>
          </div>
        </div>

        {isLoading ? (
          <div className="loading-state">
            {[1, 2, 3].map(i => (
              <div key={i} className="skeleton-card" />
            ))}
          </div>
        ) : analyses.length === 0 ? (
          <div className="empty-state">
            <div className="empty-icon">⚽</div>
            <h3>Henüz analiz yok</h3>
            <p>İlk taktik analizini sen yaz!</p>
            <button className="btn-primary" onClick={() => navigate('/create-analysis')}>
              <PlusCircle size={18} />
              Analiz Yaz
            </button>
          </div>
        ) : (
          <div className="analysis-grid">
            {analyses.map((analysis) => {
              const name = analysis.users?.name || 'Anonim';
              const avatarColor = getAvatarColor(name);
              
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
                  className="analysis-card card"
                  onClick={() => navigate(`/analysis/${analysis.id}`)}
                >
                  {/* Kart Başlığı */}
                  <div className="card-top">
                    <div className="author-row">
                      <div className="avatar" style={{ backgroundColor: avatarColor }}>
                        {name.substring(0, 2).toUpperCase()}
                      </div>
                      <div className="author-meta">
                        <span className="author-name">{name}</span>
                        <div className="author-badges">
                          {analysis.users?.badges?.[0] && (
                            <span className="user-badge">{analysis.users.badges[0]}</span>
                          )}
                          <span className="trust-score-badge">
                            <Star size={12} className="star-icon" />
                            {Math.round(analysis.users?.trust_score || 50)}
                          </span>
                        </div>
                      </div>
                    </div>
                    <div className="card-right-meta">
                      <span className={`type-tag type-${analysis.type}`}>
                        {getTypeLabel(analysis.type)}
                      </span>
                      <span className="time-ago">{getTimeAgo(analysis.created_at)}</span>
                    </div>
                  </div>

                  {/* İçerik */}
                  <div className="card-body">
                    <h3 className="analysis-title">{analysis.title || 'Başlıksız Analiz'}</h3>
                    <ExcerptText content={analysis.content} />
                  </div>

                  {/* Footer */}
                  <div className="card-footer">
                    <div className="score-row">
                      <span className="score-item">
                        <ShieldCheck size={15} className="icon-green" />
                        AI: <strong>{analysis.ai_score != null ? `%${analysis.ai_score}` : '—'}</strong>
                      </span>
                      <span className="score-item">
                        <TrendingUp size={15} className="icon-blue" />
                        Topluluk: <strong>{analysis.community_score != null ? analysis.community_score.toFixed(1) : '—'}</strong>
                      </span>
                      <span className="score-item">
                        <ShieldCheck size={15} className={postTrustScore >= 75 ? "icon-green" : "icon-orange"} />
                        Güven: <strong>{Math.round(postTrustScore)}</strong>
                      </span>
                    </div>
                    <span className="comment-count">
                      <MessageCircle size={15} />
                      0
                    </span>
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </section>
    </div>
  );
};

export default Home;
