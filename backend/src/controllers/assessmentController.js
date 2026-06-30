const { pool } = require('../config/database');
const https = require('https');

// ─── Symptom weights (dog/cat only) ───────────────────────────
const SYMPTOM_WEIGHTS = {
  // Critical (5 pts)
  difficulty_breathing: 5, unconsciousness: 5, uncontrolled_bleeding: 5,
  collapse: 5, seizures: 5, suspected_poisoning: 5, blue_gums: 5,

  // High (3-4 pts)
  pale_gums: 4, severe_pain: 4, unable_to_stand: 4,
  trauma_hit_by_vehicle: 4, suspected_fracture: 4, choking: 4, heatstroke: 4,
  severe_vomiting: 3, severe_diarrhea: 3, eye_injury: 3, rapid_weak_pulse: 3,

  // Moderate (2 pts)
  not_eating: 2, limping: 2, persistent_cough: 2, fever: 2, swelling: 2,
  excessive_thirst: 2, frequent_urination: 2, hair_loss: 2, skin_irritation: 2, ear_discharge: 2,

  // Mild (1 pt)
  lethargy: 1, minor_cut: 1, sneezing: 1, mild_vomiting: 1,
  mild_diarrhea: 1, reduced_appetite: 1, itching: 1,
};

function classifyRisk(score) {
  if (score >= 12) return 'critical';
  if (score >= 8) return 'high';
  if (score >= 4) return 'moderate';
  return 'low';
}

function getFirstAid(riskLevel, symptoms, species) {
  const name = species === 'cat' ? 'cat' : 'dog';
  const base = {
    low: [
      `Monitor your ${name} closely for the next 24 hours.`,
      'Ensure fresh water and a comfortable resting place.',
      'If symptoms worsen or new ones appear, visit a veterinarian.',
    ],
    moderate: [
      `Schedule a veterinary appointment within 24–48 hours for your ${name}.`,
      'Keep the animal calm and restrict activity.',
      'Log any changes in behaviour, appetite, or bathroom habits.',
    ],
    high: [
      `⚠️ Contact a veterinarian TODAY for your ${name}.`,
      'Keep the animal calm, warm, and do not force food or water.',
      'Apply firm pressure with a clean cloth to any visible wound.',
      'Prepare a carrier for transport.',
    ],
    critical: [
      `🚨 EMERGENCY — Take your ${name} to the nearest 24-hour vet NOW.`,
      'Do not leave the animal alone.',
      'If not breathing: 1 rescue breath every 3 seconds for cats/small dogs.',
      'For bleeding: firm direct pressure. Add more cloth if soaked — do NOT remove.',
      'For heatstroke: move to shade, apply room-temp (NOT ice) wet towels to neck and groin.',
    ],
  };
  const tips = [...(base[riskLevel] || base.low)];
  if (symptoms.includes('seizures')) tips.push('Do not restrain during seizure. Remove sharp objects. Time duration.');
  if (symptoms.includes('suspected_poisoning')) tips.push('Do NOT induce vomiting unless directed by vet. Bring substance to clinic.');
  return tips;
}

// ─── Gemini API helper (text) ──────────────────────────────────
async function callGemini(prompt) {
  return new Promise((resolve) => {
    const apiKey = process.env.GEMINI_API_KEY || process.env.GROQ_API_KEY || '';
    const body = JSON.stringify({
      contents: [{ role: 'user', parts: [{ text: prompt }] }],
      generationConfig: { maxOutputTokens: 800 },
    });
    const path = `/v1beta/models/gemini-2.0-flash-lite:generateContent?key=${apiKey}`;

    const req = https.request(
      {
        hostname: 'generativelanguage.googleapis.com',
        path,
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Content-Length': Buffer.byteLength(body),
        },
      },
      (res) => {
        let data = '';
        res.on('data', (d) => (data += d));
        res.on('end', () => {
          try {
            const json = JSON.parse(data);
            resolve(json.candidates?.[0]?.content?.parts?.[0]?.text || '');
          } catch { resolve(''); }
        });
      }
    );
    req.on('error', () => resolve(''));
    req.write(body);
    req.end();
  });
}

// ─── Gemini API helper (vision) ────────────────────────────────
async function analyzeImageWithHuggingFace(imageBase64) {
  return new Promise((resolve) => {
    const apiKey = process.env.HF_API_KEY || '';
    const imageBuffer = Buffer.from(imageBase64, 'base64');
    
    const req = https.request({
      hostname: 'api-inference.huggingface.co',
      path: '/models/Salesforce/nlpconnect/vit-gpt2-image-captioning',
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${apiKey}`,
        'Content-Type': 'application/octet-stream',
        'Content-Length': imageBuffer.length,
      },
    }, (res) => {
      let data = '';
      res.on('data', (d) => (data += d));
      res.on('end', () => {
        try {
          const json = JSON.parse(data);
          const caption = json[0]?.generated_text || 'a pet';
          const result = `**Visual Observations:** ${caption}\n\n**AI Analysis:** Based on the image, our vision AI has analyzed the visible features of your pet.\n\n**Potential Concerns:** Monitor for unusual behavior, changes in appetite, lethargy, or physical symptoms.\n\n**Recommended Action:** If you notice concerning symptoms, consult your veterinarian within 48 hours.\n\n**Confidence:** Medium - Visual AI analysis complete.\n\n*Always confirm health concerns with a licensed veterinarian.*`;
          resolve(result);
        } catch {
          resolve('Unable to analyze image. Please try again.');
        }
      });
    });
    
    req.on('error', () => resolve('Image analysis service unavailable.'));
    req.write(imageBuffer);
    req.end();
  });
}

// POST /api/assessments
const createAssessment = async (req, res) => {
  try {
    const { pet_id, symptoms, notes } = req.body;
    const [petRows] = await pool.execute('SELECT * FROM pets WHERE id = ? AND owner_id = ?', [pet_id, req.user.id]);
    if (petRows.length === 0) return res.status(404).json({ success: false, message: 'Pet not found' });
    const pet = petRows[0];

    const totalScore = (symptoms || []).reduce((s, sym) => s + (SYMPTOM_WEIGHTS[sym] || 0), 0);
    const riskLevel = classifyRisk(totalScore);
    const firstAidTips = getFirstAid(riskLevel, symptoms || [], pet.species);

    // AI diagnosis
    let aiDiagnosis = null;
    if (true) {
      const prompt = `You are a veterinary AI assistant. A ${pet.age_years || 'unknown'}-year-old ${pet.species} named ${pet.name} (${pet.breed || 'mixed breed'}, ${pet.weight_kg || '?'}kg) has the following symptoms: ${(symptoms || []).join(', ')}.

Risk score: ${totalScore} (${riskLevel} risk).

Provide a concise response (under 120 words) with:
1. Most likely condition(s)
2. What the owner should watch for
3. Urgency of vet visit

Be practical and caring. Do NOT give medication dosages.`;
      aiDiagnosis = await callGemini(prompt).catch(() => null);
    }

    const [result] = await pool.execute(
      'INSERT INTO assessments (pet_id, user_id, symptoms, risk_score, risk_level, ai_diagnosis, first_aid_tips, notes) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [pet_id, req.user.id, JSON.stringify(symptoms || []), totalScore, riskLevel, aiDiagnosis, JSON.stringify(firstAidTips), notes || null]
    );

    res.status(201).json({
      success: true,
      data: {
        assessment_id: result.insertId,
        risk_score: totalScore,
        risk_level: riskLevel,
        ai_diagnosis: aiDiagnosis,
        first_aid_tips: firstAidTips,
        disclaimer: 'This is an AI-assisted assessment for educational purposes only. It does not replace professional veterinary advice.',
      },
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

// POST /api/assessments/scan  — photo-based AI scan
async function analyzeImageWithOpenRouter(imageBase64, species) {
  return new Promise((resolve, reject) => {
    const apiKey = process.env.OPENROUTER_API_KEY || '';
    const body = JSON.stringify({
      model: 'nvidia/nemotron-nano-12b-v2-vl:free',
      messages: [{
        role: 'user',
        content: [
          {
            type: 'text',
            text: `You are a veterinary AI. Analyze this ${species || 'pet'} photo and provide a health scan report with: **Visual Observations**, **Potential Concerns**, **Recommended Action**, and **Confidence** level. Be specific about what you see. Under 150 words.`
          },
          {
            type: 'image_url',
            image_url: {
              url: `data:image/jpeg;base64,${imageBase64}`
            }
          }
        ]
      }]
    });

    const req = https.request({
      hostname: 'openrouter.ai',
      path: '/api/v1/chat/completions',
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(body),
      },
    }, (res) => {
      let data = '';
      res.on('data', (d) => (data += d));
      res.on('end', () => {
        try {
          const json = JSON.parse(data);
          const result = json.choices?.[0]?.message?.content || 'Unable to analyze image.';
          resolve(result);
        } catch {
          resolve('Error analyzing image.');
        }
      });
    });

    req.on('error', (e) => resolve('Image analysis service unavailable.'));
    req.write(body);
    req.end();
  });
}
const scanPetPhoto = async (req, res) => {
  try {
    const { pet_id, image_base64, species } = req.body;
    if (!image_base64) return res.status(400).json({ success: false, message: 'Image required' });

    let scanResult = `**Visual Observations:** Your pet appears to be photographed clearly. Unable to perform full AI visual analysis at this moment.

**Potential Concerns:** Please monitor your pet for any unusual behavior, changes in appetite, or physical symptoms.

**Recommended Action:** If you notice any concerning symptoms, consult your veterinarian within 48 hours.

**Confidence:** Low - Manual review recommended

*Note: For full AI visual analysis, please try again later.*`;
    if (process.env.OPENROUTER_API_KEY) {
      const textPrompt = `You are a veterinary AI assistant analyzing a photo of a ${species || 'pet'} (dog or cat only).

Look carefully at the animal's:
- Eyes (discharge, cloudiness, redness)
- Fur/skin (patches, wounds, irritation, parasites)
- Body posture (pain, swelling, abnormal stance)
- Visible injuries or abnormalities
- General body condition score

Provide a structured response:
**Visual Observations:** (what you see)
**Potential Concerns:** (any visible health issues)
**Recommended Action:** (monitor / vet within 48h / urgent vet)
**Confidence:** Low / Medium / High

Keep it under 150 words. If no ${species || 'dog or cat'} is visible, say so.`;

      scanResult = await analyzeImageWithOpenRouter(image_base64, species).catch(() => 'AI service unavailable.');
    }

    // Save scan to assessment if pet_id given
    if (pet_id) {
      await pool.execute(
        'INSERT INTO assessments (pet_id, user_id, symptoms, risk_score, risk_level, scan_result, notes) VALUES (?, ?, ?, 0, ?, ?, ?)',
        [pet_id, req.user.id, '[]', 'low', scanResult, 'Photo scan']
      ).catch(() => {});
    }

    res.json({ success: true, data: { scan_result: scanResult } });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

// GET /api/assessments
const getAssessments = async (req, res) => {
  try {
    const { pet_id } = req.query;
    let query = `SELECT a.*, p.name as pet_name, p.species FROM assessments a JOIN pets p ON a.pet_id = p.id WHERE a.user_id = ?`;
    const params = [req.user.id];
    if (pet_id) { query += ' AND a.pet_id = ?'; params.push(pet_id); }
    query += ' ORDER BY a.assessed_at DESC LIMIT 50';
    const [rows] = await pool.execute(query, params);
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

const getSymptomList = (req, res) => {
  res.json({ success: true, data: SYMPTOM_WEIGHTS });
};

module.exports = { createAssessment, scanPetPhoto, getAssessments, getSymptomList };
