const API_BASE_URL = import.meta.env.VITE_BACKEND_URL || 'http://localhost:3000/api';

export async function getAnalyses(sort: 'newest' | 'best' = 'newest') {
  const response = await fetch(`${API_BASE_URL}/analyses?sort=${sort}`, { cache: 'no-store' });
  if (!response.ok) throw new Error('Failed to fetch analyses');
  return response.json();
}

export async function getAnalysis(id: string) {
  const response = await fetch(`${API_BASE_URL}/analyses/${id}`, { cache: 'no-store' });
  if (!response.ok) throw new Error('Failed to fetch analysis');
  return response.json();
}

export async function createAnalysis(data: {
  title: string;
  author_id: string;
  type: string;
  content: string;
}) {
  const response = await fetch(`${API_BASE_URL}/analyses`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  });
  if (!response.ok) {
    const errData = await response.json().catch(() => ({}));
    throw new Error(errData.message || 'Failed to create analysis');
  }
  return response.json();
}

export async function getComments(analysisId: string) {
  const response = await fetch(`${API_BASE_URL}/comments?analysis_id=${analysisId}`, { cache: 'no-store' });
  if (!response.ok) throw new Error('Failed to fetch comments');
  return response.json();
}

export async function createComment(data: {
  analysis_id: string;
  author_id: string;
  content: string;
}) {
  const response = await fetch(`${API_BASE_URL}/comments`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  });
  if (!response.ok) throw new Error('Failed to create comment');
  return response.json();
}

export async function deleteComment(id: string) {
  const response = await fetch(`${API_BASE_URL}/comments/${id}`, {
    method: 'DELETE',
  });
  if (!response.ok) throw new Error('Failed to delete comment');
  return response.json();
}
