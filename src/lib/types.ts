export interface Category {
  id: number;
  name: string;
  sort_order: number;
}

export interface Subject {
  id: number;
  name: string;
  category_id: number;
  tags: string[];
  provisional_mbti: string | null;
  provisional_wing: string | null;
  is_provisional: boolean;
  created_at?: string;
}

export type Axis = "IE" | "NS" | "FT" | "JP";

export interface MbtiAxisVote {
  id: number;
  subject_id: number;
  axis: Axis;
  choice: string; // 'I' | 'E' | 'N' | 'S' | 'F' | 'T' | 'J' | 'P'
  user_id: string | null;
  is_provisional: boolean;
}

export interface WingVote {
  id: number;
  subject_id: number;
  wing: string;
  user_id: string | null;
  is_provisional: boolean;
}

export interface Profile {
  user_id: string;
  my_mbti: string | null;
  my_enneagram: number | null; // 1〜9 の数字のみ（日本語通称は使わない）
  mbti_official_taken: boolean;
  self_analysis_advanced: boolean;
  diagnosis_only: boolean;
}

export interface AddRequest {
  kind: "add" | "fix";
  name: string;
  category: string | null;
  note: string | null;
  status: string;
}
