import 'dotenv/config';
import express from 'express';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { GoogleGenAI, Type } from '@google/genai';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
app.use(express.json({ limit: '1mb' }));

const publicDir = path.join(__dirname, 'public');
if (fs.existsSync(publicDir)) {
  app.use(express.static(publicDir));
}

const restaurantsPath = path.join(__dirname, 'restaurants.json');
const RESTAURANTS = JSON.parse(fs.readFileSync(restaurantsPath, 'utf-8'));

const TAG_MAP = { s: '辣', f: '海鮮', b: '牛', v: '素' };

function searchRestaurants(input = {}) {
  const exclude = Array.isArray(input.exclude) ? input.exclude : [];
  const avoidFoods = Array.isArray(input.avoid_foods) ? input.avoid_foods : [];
  const types = Array.isArray(input.types) ? input.types : [];
  const maxPrice = Number(input.max_price) || 9999;
  const keyword = String(input.keyword || '').trim();

  let list = RESTAURANTS.filter((r) => {
    if (r.price > maxPrice) return false;
    if (types.length && !r.types.some((t) => types.includes(t))) return false;
    if (keyword) {
      const hit =
        r.name.includes(keyword) ||
        r.area.includes(keyword) ||
        r.desc.includes(keyword) ||
        r.menu.some((m) => m.n.includes(keyword));
      if (!hit) return false;
    }
    const fittingMenu = r.menu.filter((m) => {
      if (exclude.includes('v') && !m.f.includes('v')) return false;
      if (exclude.some((k) => k !== 'v' && m.f.includes(k))) return false;
      if (avoidFoods.some((food) => food && m.n.includes(food))) return false;
      return true;
    });
    return fittingMenu.length >= Math.min(2, r.menu.length);
  });

  if (input.scenario === 'date') {
    list = list.sort((a, b) => (b.at.amb + b.at.priv) - (a.at.amb + a.at.priv));
  } else if (input.scenario === 'save') {
    list = list.sort((a, b) => a.price - b.price);
  } else if (input.scenario === 'lunch') {
    list = list.sort((a, b) => (a.at.serve + a.at.wait) - (b.at.serve + b.at.wait));
  } else if (input.scenario === 'group') {
    list = list.sort((a, b) => b.at.seats - a.at.seats);
  } else if (input.scenario === 'rain') {
    list = list.sort((a, b) => (b.at.indoor * 10 + b.at.transit) - (a.at.indoor * 10 + a.at.transit));
  } else {
    list = list.sort((a, b) => b.rating - a.rating);
  }

  return list.slice(0, 6).map((r) => ({
    id: r.id,
    name: r.name,
    area: r.area,
    types: r.types,
    price_per_person: r.price,
    rating: r.rating,
    reviews: r.rc,
    hours: `${r.o}-${r.c}`,
    phone: r.phone,
    deal: r.at.deal || '無',
    indoor: r.at.indoor ? '室內' : '戶外/半戶外',
    serve_mins: r.at.serve,
    wait_mins: r.at.wait,
    seats: r.at.seats,
    desc: r.desc
  }));
}

function getRestaurant(id) {
  const r = RESTAURANTS.find((x) => x.id === id);
  if (!r) return { error: '找不到這家餐廳' };
  return {
    id: r.id,
    name: r.name,
    area: r.area,
    types: r.types,
    price_per_person: r.price,
    rating: r.rating,
    reviews: r.rc,
    hours: `${r.o}-${r.c}`,
    phone: r.phone,
    desc: r.desc,
    menu: r.menu.map((m) => ({
      name: m.n,
      price: m.p,
      tags: [...m.f].map((k) => TAG_MAP[k] || k)
    })),
    attributes: r.at
  };
}

const declarations = [
  {
    name: 'search_restaurants',
    description: '搜尋本站台中餐廳資料庫（唯一可推薦的來源）。',
    parameters: {
      type: Type.OBJECT,
      properties: {
        exclude: { type: Type.ARRAY, items: { type: Type.STRING } },
        avoid_foods: { type: Type.ARRAY, items: { type: Type.STRING } },
        types: { type: Type.ARRAY, items: { type: Type.STRING } },
        max_price: { type: Type.NUMBER },
        scenario: { type: Type.STRING },
        keyword: { type: Type.STRING },
        open_now: { type: Type.BOOLEAN }
      }
    }
  },
  {
    name: 'get_restaurant',
    description: '取得單一餐廳的完整菜單、電話、營業時間與情境屬性。',
    parameters: {
      type: Type.OBJECT,
      properties: { id: { type: Type.STRING } },
      required: ['id']
    }
  }
];

const MODEL_NAME = process.env.GEMINI_MODEL || 'gemini-3.5-flash-lite';

app.post('/api/chat', async (req, res) => {
  try {
    const apiKey = process.env.GEMINI_API_KEY;
    if (!apiKey) {
      return res.status(500).json({ error: '缺少 GEMINI_API_KEY 環境變數' });
    }

    const ai = new GoogleGenAI({ apiKey });
    const { message, contextSummary = '', history = [] } = req.body || {};
    if (!message || typeof message !== 'string') {
      return res.status(400).json({ error: '請提供 message' });
    }

    const safeHistory = Array.isArray(history)
      ? history
          .slice(-8)
          .filter((m) => m && (m.role === 'user' || m.role === 'model') && Array.isArray(m.parts))
      : [];

    const contents = [
      ...safeHistory,
      {
        role: 'user',
        parts: [{ text: `${contextSummary}\n使用者說：${message.trim()}` }]
      }
    ];

    const systemInstruction = [
      '你是「台中吃什麼」網站的 AI 美食助理，用繁體中文、口語親切地回答。',
      '1. 只能推薦 search_restaurants 工具回傳的餐廳，絕不編造店名、價格或菜色。',
      '2. 如果使用者指定了某個區域（例如大雅、沙鹿、豐原），但資料庫裡沒有該區的餐廳，必須誠實告訴使用者「目前資料庫還沒有這個區域的餐廳」，並列出資料庫裡目前有的區域（中區、西區、北區、西屯、南屯、北屯、龍井、烏日、東區、南區、大里），不要硬塞其他區的店充數。',
      '3. 回覆精簡：先一句理解需求，再列 2–3 家（店名｜每人價格｜區域 — 推薦理由）。',
      '4. 回覆最後一行固定寫「推薦卡：」加上餐廳 id（逗號分隔，例如：推薦卡：r6,r12），沒有推薦就寫「推薦卡：無」。'
    ].join('\n');

    const config = {
      systemInstruction,
      tools: [{ functionDeclarations: declarations }]
    };

    let response = await ai.models.generateContent({
      model: MODEL_NAME,
      contents,
      config
    });

    for (let step = 0; step < 6 && response.functionCalls?.length; step++) {
      const modelContent = response.candidates?.[0]?.content;
      if (modelContent) {
        contents.push(modelContent);
      } else {
        contents.push({
          role: 'model',
          parts: response.functionCalls.map((call) => ({ functionCall: call }))
        });
      }

      const functionResponseParts = response.functionCalls.map((call) => {
        const toolResult =
          call.name === 'get_restaurant'
            ? getRestaurant(call.args?.id)
            : { restaurants: searchRestaurants(call.args || {}) };

        return {
          functionResponse: {
            id: call.id,
            name: call.name,
            response: toolResult
          }
        };
      });

      contents.push({
        role: 'user',
        parts: functionResponseParts
      });

      response = await ai.models.generateContent({
        model: MODEL_NAME,
        contents,
        config
      });
    }
          if (!response.text) {
      res.json({ text: '我查完了，但沒有產生回覆文字，可以試著把條件講簡單一點再問一次喔！' });
      return;
    }
    res.json({ text: response.text || '' });
  } catch (err) {

    console.error(err);
    res.status(500).json({ error: 'Gemini API 呼叫失敗', detail: String(err?.message || err) });
  }
});

const port = Number(process.env.PORT) || 3000;
app.listen(port, () => {
  console.log(`台中吃什麼 Gemini 後端已啟動：http://localhost:${port}（模型：${MODEL_NAME}）`);
});
