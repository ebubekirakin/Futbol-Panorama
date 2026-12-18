const axios = require('axios');
require('dotenv').config();

async function test() {
  const supabaseUrl = process.env.SUPABASE_URL;
  const supabaseKey = process.env.SUPABASE_ANON_KEY;
  if (!supabaseUrl || !supabaseKey) {
    throw new Error('Set SUPABASE_URL and SUPABASE_ANON_KEY in backend/.env before running this diagnostic.');
  }
  try {
    const res = await axios.get(`${supabaseUrl}/rest/v1/users?select=id&limit=1`, {
      headers: {
        apikey: supabaseKey,
        Authorization: `Bearer ${supabaseKey}`
      }
    });
    console.log(res.data);
  } catch(e) {
    console.error(e.response ? e.response.data : e.message);
  }
}
test().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
