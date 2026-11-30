import { NextResponse } from 'next/server';

export async function GET() {
  const result = {
    nodeVersion: process.version,
    nodeEnv:     process.env.NODE_ENV,
    useSqlite:   process.env.USE_SQLITE,
    hasDbUrl:    !!process.env.DATABASE_URL,
    hasPoolerUrl: !!process.env.SUPABASE_POOLER_URL,
    dbTest:      null,
    dbError:     null,
  };

  try {
    const { Pool } = await import('pg');

    const poolerUrl = process.env.SUPABASE_POOLER_URL;
    if (!poolerUrl) {
      result.dbError = 'SUPABASE_POOLER_URL not set';
      return NextResponse.json(result, { status: 500 });
    }

    const url = new URL(poolerUrl);
    result.poolerHost = url.hostname;
    result.poolerPort = url.port;
    result.poolerUser = url.username;

    const pool = new Pool({
      host:     url.hostname,
      port:     url.port ? parseInt(url.port, 10) : 6543,
      user:     decodeURIComponent(url.username),
      password: decodeURIComponent(url.password),
      database: url.pathname.replace(/^\//, '') || 'postgres',
      ssl:      { rejectUnauthorized: false },
      max:      1,
      connectionTimeoutMillis: 10000,
    });

    const client = await pool.connect();
    const { rows } = await client.query('SELECT COUNT(*) as cnt FROM categories');
    result.dbTest = 'OK — categories: ' + rows[0].cnt;
    client.release();
    await pool.end();
  } catch (err) {
    result.dbError = err.message + ' (code=' + err.code + ')';
  }

  return NextResponse.json(result, {
    status: result.dbTest ? 200 : 500,
  });
}
