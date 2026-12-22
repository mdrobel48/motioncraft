/**
 * Optional Free CORS Proxy for Cloudflare Workers AI (BYOK)
 * Deploy this in Cloudflare Dashboard > Workers & Pages (Free tier: 100k req/day)
 *
 * The browser sends Account ID and API Token in request headers,
 * so the Worker never stores any user secrets.
 */
export default {
  async fetch(request) {
    const corsHeaders = {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'POST, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-CF-Account-ID, X-CF-Model',
    }

    if (request.method === 'OPTIONS') {
      return new Response(null, { headers: corsHeaders })
    }

    if (request.method !== 'POST') {
      return new Response(JSON.stringify({ error: 'Method not allowed' }), {
        status: 405,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const accountId = request.headers.get('X-CF-Account-ID')
    const authHeader = request.headers.get('Authorization')
    const model = request.headers.get('X-CF-Model') || '@cf/meta/llama-3.1-8b-instruct'

    if (!accountId || !authHeader) {
      return new Response(
        JSON.stringify({ error: 'Missing X-CF-Account-ID or Authorization header' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const targetUrl = `https://api.cloudflare.com/client/v4/accounts/${accountId}/ai/run/${model}`
    const body = await request.text()

    const upstream = await fetch(targetUrl, {
      method: 'POST',
      headers: {
        Authorization: authHeader,
        'Content-Type': 'application/json',
      },
      body,
    })

    const data = await upstream.text()
    return new Response(data, {
      status: upstream.status,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  },
}
