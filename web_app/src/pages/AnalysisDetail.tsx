import React, { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { ArrowLeft, ShieldCheck, TrendingUp, Clock, Star, MessageCircle, Send, Trash2 } from 'lucide-react';
import { supabase } from '../lib/supabase';
import { getAnalysis, getComments, createComment, deleteComment } from '../lib/api';
import { useAuth } from '../contexts/AuthContext';
import './AnalysisDetail.css';

interface AnalysisDetailData {
  id: string;
  title: string;
  type: string;
  content: string;
  author_id: string;
  ai_score: number | null;
  ai_feedback: string | null;
  community_score: number | null;
  created_at: string;
  trust_score?: number | null;
  users?: {
    name: string;
    trust_score: number;
    badges: string[];
  };
}

interface Comment {
  id: string;
  analysis_id: string;
  author_id: string;
  content: string;
  created_at: string;
  users?: { name: string };
}

const AnalysisDetail: React.FC = () => {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const { user } = useAuth();
  const [analysis, setAnalysis] = useState<AnalysisDetailData | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [userRating, setUserRating] = useState<number | null>(null);
  const [isLoadingRating, setIsLoadingRating] = useState(true);
  const [canRate, setCanRate] = useState(true);
  const [hoveredRating, setHoveredRating] = useState<number | null>(null);

  // Yorum state'leri
  const [comments, setComments] = useState<Comment[]>([]);
  const [isLoadingComments, setIsLoadingComments] = useState(true);
  const [commentText, setCommentText] = useState('');
  const [isSubmittingComment, setIsSubmittingComment] = useState(false);

  useEffect(() => {
    const fetchDetail = async () => {
      try {
        if (!id) return;
        const data = await getAnalysis(id);
        
        setAnalysis(data as unknown as AnalysisDetailData);

        // Kullanıcının bu analizi puanlayıp puanlayamayacağını kontrol et
        if (user) {
          setCanRate(data.author_id !== user.id);
        }
      } catch (err) {
        console.error('Analiz yüklenemedi:', err);
      } finally {
        setIsLoading(false);
      }
    };
    fetchDetail();
  }, [id, user]);

  useEffect(() => {
    const fetchComments = async () => {
      if (!id) return;
      try {
        const data = await getComments(id);
        setComments(data);
      } catch (err) {
        console.error('Yorumlar yüklenemedi:', err);
      } finally {
        setIsLoadingComments(false);
      }
    };
    fetchComments();
  }, [id]);

  useEffect(() => {
    const loadUserRating = async () => {
      if (!user || !id) {
        setIsLoadingRating(false);
        return;
      }

      try {
        const { data, error } = await supabase
          .from('evaluations')
          .select('score_1_to_10')
          .eq('user_id', user.id)
          .eq('analysis_id', id)
          .maybeSingle();

        if (error && error.code !== 'PGRST116') throw error;
        setUserRating(data?.score_1_to_10 || null);
      } catch (err) {
        console.error('Puan yüklenemedi:', err);
      } finally {
        setIsLoadingRating(false);
      }
    };

    loadUserRating();
  }, [id, user]);

  const submitRating = async (score: number) => {
    if (!user || !id) {
      alert('Puan vermek için giriş yapmalısınız');
      return;
    }

    if (!canRate) {
      alert('Kendi analizinize puan veremezsiniz');
      return;
    }

    try {
      // RPC fonksiyonu ile puan ver ve community score'u al
      const { data, error } = await supabase.rpc('upsert_evaluation', {
        p_user_id: user.id,
        p_analysis_id: id,
        p_score: score,
      });

      if (error) throw error;

      setUserRating(score);

      // Community score'u güncelle
      if (data && analysis) {
        setAnalysis({ ...analysis, community_score: data.community_score });
      }
    } catch (err: any) {
      alert(`Puan verilemedi: ${err.message}`);
    }
  };

  const submitComment = async () => {
    if (!commentText.trim()) return;
    if (!user || !id) {
      alert('Yorum yapmak için giriş yapmalısınız');
      return;
    }

    setIsSubmittingComment(true);
    try {
      await createComment({
        analysis_id: id,
        author_id: user.id,
        content: commentText.trim(),
      });
      setCommentText('');
      // Yorumları yenile
      const updated = await getComments(id);
      setComments(updated);
    } catch (err: any) {
      alert(`Yorum eklenemedi: ${err.message}`);
    } finally {
      setIsSubmittingComment(false);
    }
  };

  const handleDeleteComment = async (commentId: string) => {
    if (!user) return;
    try {
      await deleteComment(commentId);
      setComments(prev => prev.filter(c => c.id !== commentId));
    } catch (err: any) {
      alert(`Yorum silinemedi: ${err.message}`);
    }
  };

  const getTimeAgo = (dateStr: string) => {
    const diff = Date.now() - new Date(dateStr).getTime();
    const mins = Math.floor(diff / 60000);
    if (mins < 1) return 'Şimdi';
    if (mins < 60) return `${mins} dk önce`;
    const hours = Math.floor(mins / 60);
    if (hours < 24) return `${hours} saat önce`;
    return `${Math.floor(hours / 24)} gün önce`;
  };

  if (isLoading) {
    return (
      <div style={{ display: 'flex', justifyContent: 'center', padding: '4rem' }}>
        <div className="spinner" />
      </div>
    );
  }

  if (!analysis) {
    return (
      <div className="empty-state">
        <div className="empty-icon">❌</div>
        <h3>Analiz Bulunamadı</h3>
        <button className="btn-secondary" onClick={() => navigate('/')}>Geri Dön</button>
      </div>
    );
  }

  const name = analysis.users?.name || 'Anonim';
  const getAvatarColor = (n: string) => {
    const colors = ['#10B981', '#3B82F6', '#8B5CF6', '#F59E0B', '#EF4444', '#06B6D4'];
    let hash = 0;
    for (let i = 0; i < n.length; i++) hash = n.charCodeAt(i) + ((hash << 5) - hash);
    return colors[Math.abs(hash) % colors.length];
  };
  const avatarColor = getAvatarColor(name);
  
  const postTrustScore = (() => {
    if (analysis.ai_score !== null && analysis.community_score !== null) {
      return (analysis.ai_score + (analysis.community_score * 10)) / 2;
    } else if (analysis.ai_score !== null) {
      return analysis.ai_score;
    } else if (analysis.community_score !== null) {
      return analysis.community_score * 10;
    }
    return 50;
  })();

  // Split content by paragraphs
  const paragraphs = analysis.content.split('\n\n').filter(p => p.trim() !== '');

  return (
    <div className="detail-container">
      <button className="btn-back" onClick={() => navigate(-1)}>
        <ArrowLeft size={18} />
        Geri
      </button>

      <article className="detail-article">
        <header className="detail-header">
          <div className="detail-type-row">
            <span className={`type-tag type-${analysis.type}`}>
              {analysis.type === 'pre-match' ? 'Maç Öncesi' : analysis.type === 'post-match' ? 'Maç Sonu' : 'Oyuncu'}
            </span>
            <span className="detail-date">
              <Clock size={14} />
              {new Date(analysis.created_at).toLocaleDateString('tr-TR', { day: 'numeric', month: 'long', year: 'numeric', hour: '2-digit', minute: '2-digit' })}
            </span>
          </div>

          <h1 className="detail-title">{analysis.title || 'Başlıksız Analiz'}</h1>

          <div className="detail-author-card">
            <div className="detail-author-left">
              <div className="avatar" style={{ backgroundColor: avatarColor, width: 48, height: 48, fontSize: '1.2rem' }}>
                {name.substring(0, 2).toUpperCase()}
              </div>
              <div className="detail-author-info">
                <span className="detail-author-name">{name}</span>
                {analysis.users?.badges?.[0] && (
                  <span className="user-badge">{analysis.users.badges[0]}</span>
                )}
              </div>
            </div>
            
            <div className="detail-scores">
              <div className="score-box">
                <span className="score-label"><ShieldCheck size={14} className="icon-green"/> AI Skoru</span>
                <span className="score-val text-green">{analysis.ai_score ? `%${analysis.ai_score}` : '—'}</span>
              </div>
              <div className="score-box">
                <span className="score-label"><TrendingUp size={14} className="icon-blue"/> Topluluk</span>
                <span className="score-val text-blue">{analysis.community_score ? analysis.community_score.toFixed(1) : '—'}</span>
              </div>
              <div className="score-box">
                <span className="score-label">
                  <ShieldCheck size={14} className={postTrustScore >= 75 ? "icon-green" : "icon-orange"}/> Güven Skoru
                </span>
                <span className={`score-val ${postTrustScore >= 75 ? "text-green" : "text-orange"}`}>
                  {Math.round(postTrustScore)}
                </span>
              </div>
            </div>
          </div>
        </header>

        {/* Yazı İçeriği */}
        <div className="detail-content">
          {paragraphs.map((p, i) => (
            p.startsWith('![') ? (
              <div key={i} className="detail-image-placeholder">
                <div className="img-sim">Simüle Edilmiş Görsel</div>
              </div>
            ) : (
              <p key={i}>{p}</p>
            )
          ))}
        </div>

        {/* AI Yorumu */}
        {analysis.ai_feedback && (
          <div className="ai-feedback-section">
            <div className="ai-feedback-header">
              <ShieldCheck size={20} className="icon-green" />
              <h3>Yapay Zeka Yorumu</h3>
            </div>
            <div className="ai-feedback-content">
              <p>{analysis.ai_feedback}</p>
            </div>
          </div>
        )}

        {/* Puanlama Bölümü */}
        {canRate ? (
          <div className="rating-section">
            <div className="rating-header">
              <Star size={20} className="icon-primary" />
              <h3>{userRating ? `Puanınız: ${userRating}/10` : 'Bu Analizi Puanla'}</h3>
            </div>
            {isLoadingRating ? (
              <div style={{ textAlign: 'center', padding: '20px' }}>
                <div className="spinner" />
              </div>
            ) : (
              <>
                <div className="rating-buttons">
                  {[1, 2, 3, 4, 5, 6, 7, 8, 9, 10].map((score) => (
                    <button
                      key={score}
                      className={`rating-btn ${userRating === score ? 'selected' : ''} ${hoveredRating && hoveredRating >= score ? 'hovered' : ''}`}
                      onClick={() => submitRating(score)}
                      onMouseEnter={() => setHoveredRating(score)}
                      onMouseLeave={() => setHoveredRating(null)}
                    >
                      {score}
                    </button>
                  ))}
                </div>
                <p className="rating-hint">1 = Çok Kötü, 10 = Mükemmel</p>
              </>
            )}
          </div>
        ) : (
          <div className="rating-warning">
            <span className="warning-icon">⚠️</span>
            <p>Kendi analizinize puan veremezsiniz</p>
          </div>
        )}

        {/* Yorumlar Bölümü */}
        <div className="comments-section">
          <div className="comments-header">
            <MessageCircle size={20} className="icon-primary" />
            <h3>Yorumlar</h3>
            <span className="comments-count">{comments.length}</span>
          </div>

          {/* Yorum Yazma */}
          {user ? (
            <div className="comment-input-row">
              <div className="comment-avatar" style={{ backgroundColor: getAvatarColor(user.email?.split('@')[0] || 'U') }}>
                {(user.email?.substring(0, 2) || 'U').toUpperCase()}
              </div>
              <div className="comment-input-wrapper">
                <input
                  type="text"
                  placeholder="Düşüncelerini paylaş..."
                  value={commentText}
                  onChange={e => setCommentText(e.target.value)}
                  onKeyDown={e => e.key === 'Enter' && submitComment()}
                  className="comment-input"
                  maxLength={500}
                />
                <button
                  className="comment-send-btn"
                  onClick={submitComment}
                  disabled={isSubmittingComment || !commentText.trim()}
                >
                  {isSubmittingComment
                    ? <div className="spinner-sm" />
                    : <Send size={16} />}
                </button>
              </div>
            </div>
          ) : (
            <div className="comment-login-prompt">
              <p>Yorum yapmak için <button className="link-btn" onClick={() => navigate('/auth/login')}>giriş yapın</button></p>
            </div>
          )}

          {/* Yorumlar Listesi */}
          {isLoadingComments ? (
            <div style={{ textAlign: 'center', padding: '2rem' }}>
              <div className="spinner" />
            </div>
          ) : comments.length === 0 ? (
            <div className="comments-empty">
              <MessageCircle size={40} strokeWidth={1.2} />
              <p>Henüz yorum yapılmamış. İlk yorumu sen yap!</p>
            </div>
          ) : (
            <div className="comments-list">
              {comments.map(comment => {
                const commentAuthorName = comment.users?.name || 'Anonim';
                return (
                  <div key={comment.id} className="comment-card">
                    <div className="comment-avatar" style={{ backgroundColor: getAvatarColor(commentAuthorName) }}>
                      {commentAuthorName.substring(0, 2).toUpperCase()}
                    </div>
                    <div className="comment-body">
                      <div className="comment-meta">
                        <span className="comment-author">{commentAuthorName}</span>
                        <span className="comment-time">{getTimeAgo(comment.created_at)}</span>
                        {user && user.id === comment.author_id && (
                          <button className="comment-delete-btn" onClick={() => handleDeleteComment(comment.id)} title="Yorumu sil">
                            <Trash2 size={13} />
                          </button>
                        )}
                      </div>
                      <p className="comment-content">{comment.content}</p>
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      </article>
    </div>
  );
};

export default AnalysisDetail;
