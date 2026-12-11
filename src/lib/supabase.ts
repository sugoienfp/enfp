import { createClient, type SupabaseClient } from "@supabase/supabase-js";

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL;
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
  // 環境変数未設定のときに原因が分かるよう明示する
  console.warn(
    "NEXT_PUBLIC_SUPABASE_URL / NEXT_PUBLIC_SUPABASE_ANON_KEY が設定されていません。.env.local を確認してください。"
  );
}

let client: SupabaseClient | null = null;

/** ブラウザ用 Supabase クライアント（シングルトン） */
export function getSupabase(): SupabaseClient {
  if (!client) {
    client = createClient(supabaseUrl ?? "", supabaseAnonKey ?? "", {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true,
      },
    });
  }
  return client;
}

/**
 * テーブルの全行をページングして取得する。
 * PostgREST の1回あたり上限（1000行）で欠けないようにするためのもの。
 * buildQuery は範囲指定前のクエリを返す関数（order は id 順を推奨）。
 */
export async function fetchAllRows<T>(
  buildQuery: () => {
    range: (
      from: number,
      to: number
    ) => PromiseLike<{ data: T[] | null; error: unknown }>;
  }
): Promise<T[]> {
  const PAGE = 1000;
  const rows: T[] = [];
  for (let from = 0; ; from += PAGE) {
    const { data, error } = await buildQuery().range(from, from + PAGE - 1);
    if (error || !data || data.length === 0) break;
    rows.push(...data);
    if (data.length < PAGE) break;
  }
  return rows;
}
