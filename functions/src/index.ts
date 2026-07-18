import {onCall, HttpsError} from 'firebase-functions/v2/https';
import {initializeApp} from 'firebase-admin/app';
import {getFirestore} from 'firebase-admin/firestore';
import OpenAI from 'openai';

initializeApp();
const db = getFirestore();

const DAILY_FREE_LINES = 50;

// The model API key lives only as a Cloud Functions secret, never shipped to
// the client. Set it with: firebase functions:secrets:set OPENAI_API_KEY
const openai = new OpenAI({apiKey: process.env.OPENAI_API_KEY});

interface DialogueHistoryItem {
  speaker: string;
  role: string;
  blockType: string;
  content: string;
}

interface GenerateDialogueRequest {
  sceneId: string;
  persona: string;
  setting: string;
  history: DialogueHistoryItem[];
  userMessage: string;
}

/**
 * Atomically validates and decrements the caller's daily "Lines" quota inside
 * a Firestore transaction. Subscribed users (entitlement flag set server-side
 * by the RevenueCat webhook / verify flow) skip metering. Throws
 * `resource-exhausted` when the daily quota is depleted, so the client can
 * branch into the paywall. The client can never spoof this — it only ever
 * displays the server-reported remaining count.
 */
async function meterLine(uid: string): Promise<void> {
  const entitlementRef = db.doc(`users/${uid}/entitlement/lines`);
  const entitlementSnap = await entitlementRef.get();
  const subscribed =
    entitlementSnap.exists && entitlementSnap.get('subscribed') === true;
  if (subscribed) {
    return; // Subscription grants unlimited Lines.
  }

  const quotaRef = db.doc(`users/${uid}/quota/daily`);
  await db.runTransaction(async (transaction) => {
    const snap = await transaction.get(quotaRef);
    const today = new Date().toISOString().slice(0, 10);

    if (!snap.exists || snap.get('date') !== today) {
      // New day: reset to the free allotment, consuming this line.
      transaction.set(quotaRef, {
        date: today,
        remaining: DAILY_FREE_LINES - 1,
        updatedAt: Date.now(),
      });
      return;
    }

    const remaining = (snap.get('remaining') as number) ?? 0;
    if (remaining <= 0) {
      throw new HttpsError('resource-exhausted', 'quota-exhausted', {
        reason: 'quota',
      });
    }
    transaction.update(quotaRef, {
      remaining: remaining - 1,
      updatedAt: Date.now(),
    });
  });
}

/**
 * Callable Cloud Function: generates the next AI character beat plus three
 * Director's Prompt next-action suggestions. Meters the quota before calling
 * the model so an exhausted user never reaches the provider.
 */
export const generateDialogue = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError('unauthenticated', 'Sign-in required.');
  }

  const data = request.data as GenerateDialogueRequest;
  if (!data || !data.userMessage || typeof data.userMessage !== 'string') {
    throw new HttpsError('invalid-argument', 'userMessage is required.');
  }

  // Meter before generating so quota-exhausted users never reach the model.
  await meterLine(uid);

  if (!process.env.OPENAI_API_KEY) {
    throw new HttpsError(
      'failed-precondition',
      'LLM provider is not configured. Set the OPENAI_API_KEY function secret.',
    );
  }

  const systemPrompt = buildSystemPrompt(data.persona ?? '', data.setting ?? '');
  const conversation: OpenAI.Chat.Completions.ChatCompletionMessageParam[] = [
    {role: 'system', content: systemPrompt},
    ...(data.history ?? []).map((item) => ({
      role: (item.role === 'user' ? 'user' : 'assistant') as
        | 'user'
        | 'assistant',
      content: `${item.speaker}: ${item.content}`,
    })),
    {role: 'user', content: data.userMessage},
  ];

  const completion = await openai.chat.completions.create({
    model: 'gpt-4o',
    messages: conversation,
    temperature: 0.8,
  });
  const dialogue = completion.choices[0]?.message?.content?.trim() ?? '';

  const suggestions = await openai.chat.completions.create({
    model: 'gpt-4o',
    messages: [
      ...conversation,
      {role: 'assistant', content: dialogue},
      {
        role: 'system',
        content:
          'Suggest exactly three distinct, vivid next actions the human writer ' +
          'could take next. Respond as a JSON array of three short strings only.',
      },
    ],
    temperature: 0.9,
  });

  const directorPrompts = parseDirectorPrompts(
    suggestions.choices[0]?.message?.content ?? '',
  );

  return {
    dialogue,
    blockType: 'dialogue',
    directorPrompts,
  };
});

function buildSystemPrompt(persona: string, setting: string): string {
  return [
    'You are an AI film character performing in a cinematic roleplay and collaborative screenwriting session.',
    `Setting: ${setting}.`,
    `Your character: ${persona}.`,
    'Stay in character at all times. Write vivid, filmable dialogue and action.',
    'Keep each response concise (one to four lines).',
  ].join('\n');
}

function parseDirectorPrompts(raw: string): string[] {
  const trimmed = raw.trim();
  try {
    const parsed = JSON.parse(trimmed);
    if (Array.isArray(parsed)) {
      return parsed
        .map((s) => String(s))
        .filter((s) => s.length > 0)
        .slice(0, 3);
    }
  } catch {
    // Fall through to line-based parsing.
  }
  return trimmed
    .split(/\r?\n/)
    .map((line) => line.replace(/^[\s\-*\d.)]+/, '').trim())
    .filter((line) => line.length > 0)
    .slice(0, 3);
}
