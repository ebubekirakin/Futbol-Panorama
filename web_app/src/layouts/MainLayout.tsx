import React, { useState, useEffect } from 'react';
import { Outlet } from 'react-router-dom';
import Navbar from '../components/Navbar';
import { Activity, Zap, Trophy, Sparkles } from 'lucide-react';
import { supabase } from '../lib/supabase';

interface Analyst {
  name: string;
  trust_score: number;
}

const tacticsData = [
  {
    title: "Hücum Planı (4-3-3 Ofansif)",
    desc: "Top kaybından sonra 3. bölgede Gegenpressing uygulanır. Bek oyuncuları hücuma bindirirken, kanat forvetler içeri kat ederek gol arar.",
    svg: (
      <svg className="tactic-board-svg" viewBox="0 0 100 70">
        <rect x="2" y="2" width="96" height="66" className="field-line" rx="4" />
        <line x1="50" y1="2" x2="50" y2="68" className="field-line" />
        <circle cx="50" cy="35" r="10" className="field-line" />
        <circle cx="50" cy="35" r="1" fill="rgba(16, 185, 129, 0.25)" />
        <rect x="2" y="15" width="16" height="40" className="field-line" />
        <rect x="2" y="23" width="6" height="24" className="field-line" />
        <rect x="82" y="15" width="16" height="40" className="field-line" />
        <rect x="92" y="23" width="6" height="24" className="field-line" />
        
        <path d="M 20 20 Q 35 15 45 28" className="path-line" />
        <path d="M 45 28 L 60 25" className="path-line" />
        <path d="M 60 25 L 80 45" className="shoot-line" />
        
        <circle cx="20" cy="20" r="2.5" className="player-node pulsing" />
        <circle cx="45" cy="28" r="2.5" className="player-node" />
        <circle cx="60" cy="25" r="2.5" className="player-node pulsing" />
        
        <text x="35" y="26" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="55" y="40" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="72" y="28" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <circle cx="82" cy="46" r="1.5" fill="#3B82F6" />
      </svg>
    )
  },
  {
    title: "Kanat Akını (4-4-2 Klasik)",
    desc: "Orta saha ve kanat oyuncularının derinlemesine paslarıyla hücum şekillenir. Kanattan yapılan ortalarla çift santrafor gol arar.",
    svg: (
      <svg className="tactic-board-svg" viewBox="0 0 100 70">
        <rect x="2" y="2" width="96" height="66" className="field-line" rx="4" />
        <line x1="50" y1="2" x2="50" y2="68" className="field-line" />
        <circle cx="50" cy="35" r="10" className="field-line" />
        <circle cx="50" cy="35" r="1" fill="rgba(16, 185, 129, 0.25)" />
        <rect x="2" y="15" width="16" height="40" className="field-line" />
        <rect x="2" y="23" width="6" height="24" className="field-line" />
        <rect x="82" y="15" width="16" height="40" className="field-line" />
        <rect x="92" y="23" width="6" height="24" className="field-line" />
        
        <path d="M 30 35 L 50 55" className="path-line" />
        <path d="M 50 55 Q 75 60 80 50" className="path-line" />
        <path d="M 80 50 L 88 35" className="shoot-line" />
        
        <circle cx="30" cy="35" r="2.5" className="player-node" />
        <circle cx="50" cy="55" r="2.5" className="player-node pulsing" />
        <circle cx="80" cy="50" r="2.5" className="player-node" />
        <circle cx="88" cy="35" r="2.5" className="player-node pulsing" />
        
        <text x="45" y="28" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="68" y="42" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="84" y="18" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
      </svg>
    )
  },
  {
    title: "Hızlı Geçiş (3-5-2 Kontra)",
    desc: "Kalabalık orta saha ile top kazanılır. Hızlı ve dikine paslarla savunma arkasına sarkan iki forvet buluşturulur.",
    svg: (
      <svg className="tactic-board-svg" viewBox="0 0 100 70">
        <rect x="2" y="2" width="96" height="66" className="field-line" rx="4" />
        <line x1="50" y1="2" x2="50" y2="68" className="field-line" />
        <circle cx="50" cy="35" r="10" className="field-line" />
        <circle cx="50" cy="35" r="1" fill="rgba(16, 185, 129, 0.25)" />
        <rect x="2" y="15" width="16" height="40" className="field-line" />
        <rect x="2" y="23" width="6" height="24" className="field-line" />
        <rect x="82" y="15" width="16" height="40" className="field-line" />
        <rect x="92" y="23" width="6" height="24" className="field-line" />
        
        <path d="M 15 35 L 40 35" className="path-line" />
        <path d="M 40 35 Q 65 20 85 20" className="path-line" />
        <path d="M 85 20 L 92 32" className="shoot-line" />
        
        <circle cx="15" cy="35" r="2.5" className="player-node" />
        <circle cx="40" cy="35" r="2.5" className="player-node pulsing" />
        <circle cx="85" cy="20" r="2.5" className="player-node pulsing" />
        <circle cx="92" cy="32" r="2.5" className="player-node" />
        
        <text x="30" y="45" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="60" y="28" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="80" y="45" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
      </svg>
    )
  },
  {
    title: "Oyun Kurucu (4-2-3-1 Taktiksel)",
    desc: "Çift pivot ile savunma güvenliği sağlanır. Yaratıcı 10 numara üzerinden şekillenen ataklarla tek santrafor desteklenir.",
    svg: (
      <svg className="tactic-board-svg" viewBox="0 0 100 70">
        <rect x="2" y="2" width="96" height="66" className="field-line" rx="4" />
        <line x1="50" y1="2" x2="50" y2="68" className="field-line" />
        <circle cx="50" cy="35" r="10" className="field-line" />
        <circle cx="50" cy="35" r="1" fill="rgba(16, 185, 129, 0.25)" />
        <rect x="2" y="15" width="16" height="40" className="field-line" />
        <rect x="2" y="23" width="6" height="24" className="field-line" />
        <rect x="82" y="15" width="16" height="40" className="field-line" />
        <rect x="92" y="23" width="6" height="24" className="field-line" />
        
        <path d="M 20 35 L 42 35" className="path-line" />
        <path d="M 42 35 Q 65 35 65 20" className="path-line" />
        <path d="M 65 20 L 85 35" className="shoot-line" />
        
        <circle cx="20" cy="35" r="2.5" className="player-node" />
        <circle cx="42" cy="35" r="2.5" className="player-node pulsing" />
        <circle cx="65" cy="20" r="2.5" className="player-node pulsing" />
        <circle cx="85" cy="35" r="2.5" className="player-node" />
        
        <text x="35" y="20" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="55" y="50" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="75" y="25" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
      </svg>
    )
  },
  {
    title: "Katı Defans (5-3-2 Blok)",
    desc: "Derin ve kalabalık savunma hattıyla rakip hücumcular kilitlenir. Kazanılan toplarla ani kontra atak fırsatları aranır.",
    svg: (
      <svg className="tactic-board-svg" viewBox="0 0 100 70">
        <rect x="2" y="2" width="96" height="66" className="field-line" rx="4" />
        <line x1="50" y1="2" x2="50" y2="68" className="field-line" />
        <circle cx="50" cy="35" r="10" className="field-line" />
        <circle cx="50" cy="35" r="1" fill="rgba(16, 185, 129, 0.25)" />
        <rect x="2" y="15" width="16" height="40" className="field-line" />
        <rect x="2" y="23" width="6" height="24" className="field-line" />
        <rect x="82" y="15" width="16" height="40" className="field-line" />
        <rect x="92" y="23" width="6" height="24" className="field-line" />
        
        <path d="M 15 20 L 12 35" className="path-line" />
        <path d="M 12 35 L 30 50" className="path-line" />
        <path d="M 30 50 L 75 55" className="shoot-line" />
        
        <circle cx="15" cy="20" r="2.5" className="player-node" />
        <circle cx="12" cy="35" r="2.5" className="player-node" />
        <circle cx="30" cy="50" r="2.5" className="player-node pulsing" />
        <circle cx="75" cy="55" r="2.5" className="player-node pulsing" />
        
        <text x="40" y="20" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="45" y="38" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="65" y="25" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
      </svg>
    )
  },
  {
    title: "Dar Elmas (4-1-2-1-2)",
    desc: "Orta sahada elmas diziliş ile sayısal üstünlük kurulur. Kısa ve hızlı paslarla merkezden ceza sahasına sızma hedeflenir.",
    svg: (
      <svg className="tactic-board-svg" viewBox="0 0 100 70">
        <rect x="2" y="2" width="96" height="66" className="field-line" rx="4" />
        <line x1="50" y1="2" x2="50" y2="68" className="field-line" />
        <circle cx="50" cy="35" r="10" className="field-line" />
        <circle cx="50" cy="35" r="1" fill="rgba(16, 185, 129, 0.25)" />
        <rect x="2" y="15" width="16" height="40" className="field-line" />
        <rect x="2" y="23" width="6" height="24" className="field-line" />
        <rect x="82" y="15" width="16" height="40" className="field-line" />
        <rect x="92" y="23" width="6" height="24" className="field-line" />
        
        <path d="M 30 35 L 45 20" className="path-line" />
        <path d="M 45 20 L 45 50" className="path-line" />
        <path d="M 45 50 L 60 35" className="path-line" />
        <path d="M 60 35 L 85 35" className="shoot-line" />
        
        <circle cx="30" cy="35" r="2.5" className="player-node" />
        <circle cx="45" cy="20" r="2.5" className="player-node pulsing" />
        <circle cx="45" cy="50" r="2.5" className="player-node pulsing" />
        <circle cx="60" cy="35" r="2.5" className="player-node pulsing" />
        <circle cx="85" cy="35" r="2.5" className="player-node" />
        
        <text x="38" y="12" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="52" y="56" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
        <text x="70" y="28" fill="rgba(239, 68, 68, 0.4)" fontSize="6" fontWeight="bold">X</text>
      </svg>
    )
  }
];

interface RealMatch {
  matchID: number;
  team1: string;
  team2: string;
  date: string;
  probability: { home: number; draw: number; away: number };
  analysis: string;
}

const TEAM_TRANSLATIONS: Record<string, string> = {
  'Mexiko': 'Meksika',
  'Südafrika': 'Güney Afrika',
  'Südkorea': 'Güney Kore',
  'Tschechien': 'Çekya',
  'Kanada': 'Kanada',
  'Bosnien und Herzegowina': 'Bosna Hersek',
  'Bosnien-Herzegowina': 'Bosna Hersek',
  'Frankreich': 'Fransa',
  'Italien': 'İtalya',
  'Spanien': 'İspanya',
  'England': 'İngiltere',
  'Deutschland': 'Almanya',
  'Argentinien': 'Arjantin',
  'Brasilien': 'Brezilya',
  'Niederlande': 'Hollanda',
  'Belgien': 'Belçika',
  'Kroatien': 'Hırvatistan',
  'Portugal': 'Portekiz',
  'Schweiz': 'İsviçre',
  'Dänemark': 'Danimarka',
  'Schweden': 'İsveç',
  'Polen': 'Polonya',
  'Österreich': 'Avusturya',
  'Türkei': 'Türkiye',
  'Ungarn': 'Macaristan',
  'Schottland': 'İskoçya',
  'Slowakei': 'Slovakya',
  'Rumänien': 'Romanya',
  'Slowenien': 'Slovenya',
  'Georgien': 'Gürcistan',
  'Albanien': 'Arnavutluk',
  'Serbien': 'Sırbistan',
  'Irland': 'İrlanda',
  'Nordirland': 'Kuzey İrlanda',
  'Wales': 'Galler',
  'Ukraine': 'Ukrayna',
  'Griechenland': 'Yunanistan',
  'Finnland': 'Finlandiya',
  'Island': 'İzlanda',
  'Marokko': 'Fas',
  'Kamerun': 'Kamerun',
  'Senegal': 'Senegal',
  'Ghana': 'Gana',
  'Tunesien': 'Tunus',
  'Ägypten': 'Mısır',
  'Algerien': 'Cezayir',
  'Nigeria': 'Nijerya',
  'Elfenbeinküste': 'Fildişi Sahili',
  'Japan': 'Japonya',
  'Australien': 'Avustralya',
  'Saudi-Arabien': 'Suudi Arabistan',
  'Iran': 'İran',
  'Irak': 'Irak',
  'Katar': 'Katar',
  'Uruguay': 'Uruguay',
  'Kolumbien': 'Kolombiya',
  'Chile': 'Şili',
  'Peru': 'Peru',
  'Ecuador': 'Ekvador',
  'Paraguay': 'Paraguay',
  'Venezuela': 'Venezuela',
  'Bolivien': 'Bolivya',
  'USA': 'ABD',
  'Vereinigte Staaten': 'ABD',
  'Costa Rica': 'Kosta Rika',
  'Honduras': 'Honduras',
  'Jamaika': 'Jamaika',
  'Neuseeland': 'Yeni Zelanda',
  'China': 'Çin',
  'Bayern München': 'Bayern Münih',
  'Hertha BSC': 'Hertha Berlin'
};

const translateTeam = (name: string): string => {
  return TEAM_TRANSLATIONS[name] || name;
};

const MainLayout: React.FC = () => {
  const [expandedCard, setExpandedCard] = useState<string | null>(null);
  const [tacticIndex, setTacticIndex] = useState(0);
  const [realMatches, setRealMatches] = useState<RealMatch[]>([]);
  const [realMatchesLoading, setRealMatchesLoading] = useState(true);
  const [dbStats, setDbStats] = useState({
    totalAnalyses: 38,
    avgAiScore: 68.4,
    topAnalysts: [] as Analyst[]
  });

  const generatePrediction = (t1: string, t2: string, id: number) => {
    const seed = (id * 9301 + 49297) % 233280;
    const home = seed % 30 + 35; // 35 - 65
    const draw = (seed >> 2) % 15 + 15; // 15 - 30
    const away = 100 - home - draw;
    
    let analysis = "";
    if (home > away + 8) {
      analysis = `Ev sahibi ${t1} hücum gücü ve turnuva formuyla öne çıkıyor. Konuk ekip ${t2} savunmada kalıp hızlı geçişlerle pozisyon arayacaktır.`;
    } else if (away > home + 8) {
      analysis = `Deplasman ekibi ${t2} son maçlardaki dinamik oyunuyla bir adım önde. Ev sahibi ${t1} takımının kompakt savunma bloğuyla başlaması kritik olacaktır.`;
    } else {
      analysis = `Her iki ekibin de taktik şablonları oldukça dengeli. Orta alanda yoğun ikili mücadelelerin geçeceği, az gollü bir karşılaşma bekliyoruz.`;
    }

    return {
      probability: { home, draw, away },
      analysis
    };
  };

  // Fetch real statistics from Supabase
  useEffect(() => {
    const fetchDbStats = async () => {
      try {
        const { count } = await supabase
          .from('analyses')
          .select('*', { count: 'exact', head: true });

        const { data: usersData } = await supabase
          .from('users')
          .select('name, trust_score')
          .order('trust_score', { ascending: false })
          .limit(3);

        const { data: analysesData } = await supabase
          .from('analyses')
          .select('ai_score');

        let avg = 72; // default fallback
        if (analysesData && analysesData.length > 0) {
          const scores = analysesData.map(a => a.ai_score).filter((s): s is number => s !== null);
          if (scores.length > 0) {
            avg = scores.reduce((a, b) => a + b, 0) / scores.length;
          }
        }

        setDbStats({
          totalAnalyses: count || 38,
          avgAiScore: parseFloat(avg.toFixed(1)),
          topAnalysts: usersData || []
        });
      } catch (err) {
        console.error('Failed to load sidebar real stats:', err);
      }
    };

    fetchDbStats();
  }, []);

  // Fetch real matches dynamically
  useEffect(() => {
    const fetchRealMatches = async () => {
      setRealMatchesLoading(true);
      try {
        let fetched: any[] = [];
        
        // 1. Try to fetch World Cup 2026 matches (wm26)
        try {
          const res = await fetch('https://api.openligadb.de/getmatchdata/wm26');
          if (res.ok) {
            const data = await res.json();
            if (data && data.length > 0) {
              fetched = data;
            }
          }
        } catch (e) {
          console.warn('Failed to fetch wm26, trying bl1...', e);
        }

        // 2. Fallback to Bundesliga if empty
        if (fetched.length === 0) {
          try {
            const res = await fetch('https://api.openligadb.de/getmatchdata/bl1');
            if (res.ok) {
              const data = await res.json();
              if (data && data.length > 0) {
                fetched = data;
              }
            }
          } catch (e) {
            console.warn('Failed to fetch bl1...', e);
          }
        }

        if (fetched.length > 0) {
          // Sort matches by date
          const sorted = [...fetched].sort((a, b) => 
            new Date(a.matchDateTime).getTime() - new Date(b.matchDateTime).getTime()
          );

          // Take first 3 matches
          const mapped = sorted.slice(0, 3).map((m: any) => {
            const t1 = translateTeam(m.team1.teamName);
            const t2 = translateTeam(m.team2.teamName);
            const { probability, analysis } = generatePrediction(t1, t2, m.matchID);
            
            // Format match date (e.g. "14 Haz, 19:00")
            const dateObj = new Date(m.matchDateTime);
            const formattedDate = dateObj.toLocaleDateString('tr-TR', {
              day: 'numeric',
              month: 'short',
              hour: '2-digit',
              minute: '2-digit'
            });

            return {
              matchID: m.matchID,
              team1: t1,
              team2: t2,
              date: formattedDate,
              probability,
              analysis
            };
          });
          setRealMatches(mapped);
        } else {
          // Hard mock fallback if all fails
          const mock = [
            {
              matchID: 10001,
              team1: "Real Madrid",
              team2: "Bayern Münih",
              date: "12 Haz, 22:00",
              probability: { home: 48, draw: 24, away: 28 },
              analysis: "Ev sahibi Real Madrid ev saha avantajıyla favori. Bayern Münih geçiş hücumlarında şans arayacak."
            },
            {
              matchID: 10002,
              team1: "Manchester City",
              team2: "Arsenal",
              date: "14 Haz, 18:30",
              probability: { home: 54, draw: 22, away: 24 },
              analysis: "Manchester City topa sahip olma oyunuyla baskı kuracak. Arsenal kompakt savunmayla yanıt verecektir."
            },
            {
              matchID: 10003,
              team1: "İtalya",
              team2: "İspanya",
              date: "15 Haz, 22:00",
              probability: { home: 34, draw: 32, away: 34 },
              analysis: "Dünya Kupası devler karşılaşması dengeli geçmeye aday. İki takımın da orta saha kontrolü ön planda olacak."
            }
          ];
          setRealMatches(mock);
        }
      } catch (err) {
        console.error('Failed to load matches:', err);
      } finally {
        setRealMatchesLoading(false);
      }
    };

    fetchRealMatches();
  }, []);

  const getAvatarColor = (name: string) => {
    const colors = ['#10B981', '#3B82F6', '#8B5CF6', '#F59E0B', '#EF4444', '#06B6D4'];
    let hash = 0;
    for (let i = 0; i < name.length; i++) hash = name.charCodeAt(i) + ((hash << 5) - hash);
    return colors[Math.abs(hash) % colors.length];
  };

  const handleCardClick = (cardId: string) => {
    setExpandedCard(prev => (prev === cardId ? null : cardId));
  };

  const handlePrevTactic = (e: React.MouseEvent) => {
    e.stopPropagation();
    setTacticIndex(prev => (prev === 0 ? tacticsData.length - 1 : prev - 1));
  };

  const handleNextTactic = (e: React.MouseEvent) => {
    e.stopPropagation();
    setTacticIndex(prev => (prev === tacticsData.length - 1 ? 0 : prev + 1));
  };

  return (
    <div className="app-container">
      {/* Grid background & ambient glow blobs */}
      <div className="bg-grid-pattern" />
      <div className="bg-glow-container">
        <div className="bg-glow-blob green" />
        <div className="bg-glow-blob blue" />
        <div className="bg-glow-blob purple" />
      </div>

      <Navbar />

      <div className="layout-body-wrapper">
        {/* Devasa Arka Plan Taktik Filigranları */}
        <svg className="bg-floating-tactic t1" viewBox="0 0 100 100" fill="none" stroke="currentColor" strokeWidth="0.4">
          <path d="M 10 10 Q 50 20 80 50" strokeDasharray="2,2" />
          <path d="M 80 50 L 90 40 M 80 50 L 70 50" />
          <circle cx="10" cy="10" r="3" />
          <circle cx="40" cy="20" r="3" />
          <circle cx="80" cy="50" r="3" />
          <text x="15" y="15" fontSize="4" fill="currentColor" opacity="0.6">PASS</text>
          <text x="85" y="55" fontSize="4" fill="currentColor" opacity="0.6">RUN</text>
        </svg>

        <svg className="bg-floating-tactic t2" viewBox="0 0 100 100" fill="none" stroke="currentColor" strokeWidth="0.4">
          <rect x="10" y="10" width="80" height="80" rx="5" />
          <rect x="25" y="10" width="50" height="30" />
          <rect x="38" y="10" width="24" height="10" />
          <path d="M 50 10 L 50 90" />
          <circle cx="50" cy="40" r="8" />
          <path d="M 30 70 L 50 30 L 70 70" strokeDasharray="3,3" />
        </svg>

        <svg className="bg-floating-tactic t3" viewBox="0 0 100 100" fill="none" stroke="currentColor" strokeWidth="0.4">
          <path d="M 10 90 A 80 80 0 0 1 90 10" />
          <path d="M 20 80 A 60 60 0 0 1 80 20" strokeDasharray="2,2" />
          <path d="M 90 90 L 10 10" />
          <circle cx="50" cy="50" r="5" />
        </svg>

        {/* Left Decor Panel */}
        <aside className="side-panel left-panel">
          {/* Tactical board mini preview */}
          <div 
            className={`decor-card taktik-board-card ${expandedCard === 'taktik' ? 'expanded' : ''}`}
            onClick={() => handleCardClick('taktik')}
          >
            <div className="decor-card-header">
              <span className="pulse-dot" />
              <h4>Taktik Tahtası</h4>
            </div>
            <div className="tactic-board-preview">
              <button className="tactic-nav-btn prev" onClick={handlePrevTactic}>
                &larr;
              </button>
              {tacticsData[tacticIndex].svg}
              <button className="tactic-nav-btn next" onClick={handleNextTactic}>
                &rarr;
              </button>
            </div>
            
            <div className="tactic-dots">
              {tacticsData.map((_, idx) => (
                <span 
                  key={idx} 
                  className={`tactic-dot ${idx === tacticIndex ? 'active' : ''}`}
                  onClick={(e) => {
                    e.stopPropagation();
                    setTacticIndex(idx);
                  }}
                />
              ))}
            </div>

            <div className="decor-card-expanded-content">
              <div className="taktik-details">
                <span className="taktik-details-title">{tacticsData[tacticIndex].title}</span>
                <p>{tacticsData[tacticIndex].desc}</p>
              </div>
            </div>
          </div>

          {/* Top Analysts Widget (Real data) */}
          <div 
            className={`decor-card top-analysts-card ${expandedCard === 'top_analysts' ? 'expanded' : ''}`}
            onClick={() => handleCardClick('top_analysts')}
          >
            <div className="decor-card-header">
              <Trophy size={14} style={{ color: '#F59E0B' }} />
              <h4>Lider Analistler</h4>
            </div>
            <div className="side-analysts-list">
              {dbStats.topAnalysts.slice(0, 1).map((analyst) => (
                <div key={analyst.name} className="side-analyst-row">
                  <span className="side-analyst-rank rank-1">1.</span>
                  <div 
                    className="side-analyst-avatar" 
                    style={{ backgroundColor: getAvatarColor(analyst.name) }}
                  >
                    {analyst.name.substring(0, 2).toUpperCase()}
                  </div>
                  <span className="side-analyst-name">{analyst.name}</span>
                  <span className="side-analyst-score">{analyst.trust_score} Puan</span>
                </div>
              ))}
              {dbStats.topAnalysts.length === 0 && (
                <p style={{ fontSize: '0.78rem' }}>Yükleniyor...</p>
              )}
            </div>
            <div className="decor-card-expanded-content">
              <div className="side-analysts-list">
                {dbStats.topAnalysts.slice(1, 3).map((analyst, index) => (
                  <div key={analyst.name} className="side-analyst-row">
                    <span className={`side-analyst-rank rank-${index + 2}`}>{index + 2}.</span>
                    <div 
                      className="side-analyst-avatar" 
                      style={{ backgroundColor: getAvatarColor(analyst.name) }}
                    >
                      {analyst.name.substring(0, 2).toUpperCase()}
                    </div>
                    <span className="side-analyst-name">{analyst.name}</span>
                    <span className="side-analyst-score">{analyst.trust_score} Puan</span>
                  </div>
                ))}
              </div>
            </div>
          </div>

          {/* Hot trends tag cloud */}
          <div 
            className={`decor-card popular-tactics-card ${expandedCard === 'tactics_cloud' ? 'expanded' : ''}`}
            onClick={() => handleCardClick('tactics_cloud')}
          >
            <div className="decor-card-header">
              <Zap size={14} style={{ color: '#10B981' }} />
              <h4>Popüler Taktikler</h4>
            </div>
            <div className="tactical-tags">
              <span className="tactic-tag">#Gegenpress</span>
              <span className="tactic-tag">#LowBlock</span>
              <span className="tactic-tag">#Sahte9</span>
              <span className="tactic-tag">#GeçişOyunu</span>
            </div>
            <div className="decor-card-expanded-content">
              <div className="tactic-expl-list">
                <div className="tactic-expl-item">
                  <span className="tactic-expl-name">#Gegenpress</span>
                  <p>Top kaybedildiğinde hemen 6 saniye şok pres ile geri kazanma taktiği.</p>
                </div>
                <div className="tactic-expl-item">
                  <span className="tactic-expl-name">#LowBlock</span>
                  <p>Kendi yarı sahasında kalabalık savunma hattıyla alan daraltma.</p>
                </div>
                <div className="tactic-expl-item">
                  <span className="tactic-expl-name">#Sahte9</span>
                  <p>Santraforun geriye çekilerek orta sahayı üçlemesi ve rakip stoperlerin pozisyonunu bozması.</p>
                </div>
                <div className="tactic-expl-item">
                  <span className="tactic-expl-name">#GeçişOyunu</span>
                  <p>Top kazanıldıktan sonra hızlı ve dikine paslarla en kısa sürede rakip kaleye gitme taktiği.</p>
                </div>
              </div>
            </div>
          </div>
        </aside>

        {/* Main Content wrapper */}
        <main className="main-content">
          <Outlet />
        </main>

        {/* Right Decor Panel */}
        <aside className="side-panel right-panel">
          {/* AI Scanner animation */}
          <div 
            className={`decor-card radar-scan-card ${expandedCard === 'radar' ? 'expanded' : ''}`}
            onClick={() => handleCardClick('radar')}
          >
            <div className="decor-card-header">
              <span className="pulse-dot" style={{ backgroundColor: '#3B82F6', boxShadow: '0 0 8px #3B82F6' }} />
              <h4>AI Analiz Radarı</h4>
            </div>
            <div className="radar-scan-preview">
              <svg className="radar-svg" viewBox="0 0 100 100">
                <defs>
                  <linearGradient id="radarSweepGrad" x1="0%" y1="0%" x2="100%" y2="100%">
                    <stop offset="0%" stopColor="#3B82F6" stopOpacity="0.4" />
                    <stop offset="50%" stopColor="#3B82F6" stopOpacity="0.1" />
                    <stop offset="100%" stopColor="#3B82F6" stopOpacity="0" />
                  </linearGradient>
                </defs>
                
                {/* Radar grid circles */}
                <circle cx="50" cy="50" r="45" className="grid-circle" />
                <circle cx="50" cy="50" r="30" className="grid-circle" />
                <circle cx="50" cy="50" r="15" className="grid-circle" />
                
                {/* Crosshairs */}
                <line x1="5" y1="50" x2="95" y2="50" className="grid-circle" />
                <line x1="50" y1="5" x2="50" y2="95" className="grid-circle" />
                
                {/* Sweeper */}
                <path d="M 50 50 L 50 5 A 45 45 0 0 1 95 50 Z" className="radar-sweep" />
                
                {/* Targets detected */}
                <circle cx="30" cy="35" r="2.5" className="radar-dot" style={{ animationDelay: '0.5s' }} />
                <circle cx="75" cy="40" r="2" className="radar-dot" style={{ animationDelay: '1.2s' }} />
                <circle cx="60" cy="70" r="2.5" className="radar-dot" style={{ animationDelay: '2s' }} />
              </svg>
            </div>
            <div className="decor-card-expanded-content">
              <div className="ai-scan-logs">
                <div className="ai-log-entry">&gt; Yapay Zeka Tarama Motoru başlatıldı...</div>
                <div className="ai-log-entry">&gt; 4 aktif taktiksel trend takip ediliyor.</div>
                <div className="ai-log-entry">&gt; Son topluluk skorları analiz ediliyor...</div>
                <div className="ai-log-entry">&gt; Veritabanı istatistikleri başarıyla güncellendi.</div>
              </div>
            </div>
          </div>

          {/* AI Derby Predictions Widget */}
          <div 
            className={`decor-card predictions-card ${expandedCard === 'predictions' ? 'expanded' : ''}`}
            onClick={() => handleCardClick('predictions')}
          >
            <div className="decor-card-header">
              <Sparkles size={14} style={{ color: '#3B82F6' }} />
              <h4>AI Maç Tahminleri</h4>
            </div>
            <div className="predictions-list" style={{ display: 'flex', flexDirection: 'column', gap: '0.65rem' }}>
              {realMatchesLoading ? (
                <p style={{ fontSize: '0.78rem' }}>Yükleniyor...</p>
              ) : (
                realMatches.map((m) => (
                  <div key={m.matchID} className="prediction-match-item" style={{ display: 'flex', flexDirection: 'column', gap: '0.2rem' }}>
                    <div className="prediction-match-teams" style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.76rem', fontWeight: 700, color: 'var(--text-main)' }}>
                      <span>{m.team1} - {m.team2}</span>
                      <span style={{ fontSize: '0.66rem', color: 'var(--text-muted)' }}>{m.date}</span>
                    </div>
                    <div className="prediction-bar-container">
                      <div className="prediction-bar-fill home" style={{ width: `${m.probability.home}%` }} title={`Ev Sahibi: %${m.probability.home}`} />
                      <div className="prediction-bar-fill draw" style={{ width: `${m.probability.draw}%` }} title={`Beraberlik: %${m.probability.draw}`} />
                      <div className="prediction-bar-fill away" style={{ width: `${m.probability.away}%` }} title={`Deplasman: %${m.probability.away}`} />
                    </div>
                    <div className="prediction-prob-labels" style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.64rem', color: 'var(--text-muted)' }}>
                      <span>%{m.probability.home} (MS 1)</span>
                      <span>%{m.probability.draw} (X)</span>
                      <span>%{m.probability.away} (MS 2)</span>
                    </div>
                  </div>
                ))
              )}
            </div>
            <div className="decor-card-expanded-content">
              <div className="predictions-details-list" style={{ display: 'flex', flexDirection: 'column', gap: '0.75rem' }}>
                {realMatches.map((m) => (
                  <div key={m.matchID} className="prediction-detail-item" style={{ borderBottom: '1px dashed rgba(255, 255, 255, 0.05)', paddingBottom: '0.5rem', marginBottom: '0.1rem' }}>
                    <span className="taktik-details-title" style={{ display: 'block', fontWeight: 700, fontSize: '0.76rem', color: 'var(--text-main)', marginBottom: '0.15rem' }}>
                      {m.team1} - {m.team2}
                    </span>
                    <p style={{ margin: 0, fontSize: '0.72rem', color: 'var(--text-muted)', lineHeight: '1.4' }}>{m.analysis}</p>
                  </div>
                ))}
              </div>
            </div>
          </div>

          {/* Metrics stats */}
          <div 
            className={`decor-card metrics-card ${expandedCard === 'metrics' ? 'expanded' : ''}`}
            onClick={() => handleCardClick('metrics')}
          >
            <div className="decor-card-header">
              <Activity size={14} style={{ color: '#3B82F6' }} />
              <h4>Metrikler</h4>
            </div>
            <div className="decor-stats-list">
              <div className="decor-stat-item">
                <div className="decor-stat-label-row">
                  <span>Toplam Analiz</span>
                  <span className="decor-stat-value">{dbStats.totalAnalyses}</span>
                </div>
                <div className="decor-stat-bar-bg">
                  <div className="decor-stat-bar-fill" style={{ width: `${Math.min(dbStats.totalAnalyses * 2, 100)}%` }} />
                </div>
              </div>

              <div className="decor-stat-item">
                <div className="decor-stat-label-row">
                  <span>AI İsabet Oranı</span>
                  <span className="decor-stat-value">%{dbStats.avgAiScore}</span>
                </div>
                <div className="decor-stat-bar-bg">
                  <div className="decor-stat-bar-fill" style={{ width: `${dbStats.avgAiScore}%`, background: 'linear-gradient(90deg, #3B82F6, #10B981)' }} />
                </div>
              </div>
            </div>
            <div className="decor-card-expanded-content">
              <div className="decor-stats-list">
                <div className="decor-stat-item">
                  <div className="decor-stat-label-row">
                    <span>Aktif Yazarlar</span>
                    <span className="decor-stat-value">12+</span>
                  </div>
                  <div className="decor-stat-bar-bg">
                    <div className="decor-stat-bar-fill" style={{ width: '60%', background: 'linear-gradient(90deg, #8B5CF6, #3B82F6)' }} />
                  </div>
                </div>
              </div>
            </div>
          </div>
        </aside>
      </div>
    </div>
  );
};

export default MainLayout;
