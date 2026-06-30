const { pool } = require('../config/database');
const Groq = require('groq-sdk');

const groq = new Groq({ apiKey: process.env.GROQ_API_KEY });

const chat = async (req, res) => {
  try {
    const { message, pet_id, history } = req.body;
    if (!message) return res.status(400).json({ success: false, message: 'Message required' });

    if (!process.env.GROQ_API_KEY) {
      return res.json({
        success: true,
        data: { reply: '🔑 AI assistant requires GROQ_API_KEY in your .env file.' }
      });
    }

    let petContext = '';
    if (pet_id) {
      const [rows] = await pool.execute(
        'SELECT * FROM pets WHERE id = ? AND owner_id = ?',
        [pet_id, req.user.id]
      );
      if (rows.length > 0) {
        const p = rows[0];
        petContext = `Current pet: ${p.name}, ${p.age_years} year old ${p.species} (${p.breed || 'mixed'}, ${p.weight_kg}kg, ${p.gender}).`;
      }
    }

    const systemPrompt = `You are PawCare AI, a friendly veterinary assistant for dogs and cats only. ${petContext}
- Answer pet health questions clearly
- Recommend vet visits for serious symptoms
- Keep answers under 100 words
- Never give medication dosages
- End urgent responses with 🚨 See a vet immediately`;

    const messages = [{ role: 'system', content: systemPrompt }];

    if (Array.isArray(history)) {
      history.slice(-6).forEach(h => {
        messages.push({ role: h.role === 'assistant' ? 'assistant' : 'user', content: h.message });
      });
    }

    messages.push({ role: 'user', content: message });

    const completion = await groq.chat.completions.create({
      model: 'llama-3.1-8b-instant',
      messages,
      max_tokens: 300,
    });

    const reply = completion.choices[0]?.message?.content || 'I am unable to respond right now.';

    await pool.execute(
      'INSERT INTO chat_history (user_id, pet_id, role, message) VALUES (?, ?, ?, ?)',
      [req.user.id, pet_id || null, 'user', message]
    ).catch(() => {});

    await pool.execute(
      'INSERT INTO chat_history (user_id, pet_id, role, message) VALUES (?, ?, ?, ?)',
      [req.user.id, pet_id || null, 'assistant', reply]
    ).catch(() => {});

    res.json({ success: true, data: { reply } });

  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

const getChatHistory = async (req, res) => {
  try {
    const [rows] = await pool.execute(
      'SELECT * FROM chat_history WHERE user_id = ? ORDER BY created_at DESC LIMIT 100',
      [req.user.id]
    );
    res.json({ success: true, data: rows.reverse() });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

module.exports = { chat, getChatHistory };