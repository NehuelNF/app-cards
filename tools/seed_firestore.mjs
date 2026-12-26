/**
 * Script de carga masiva (seed) para Cloud Firestore — Entre Dos.
 * Soporta cualquier cantidad de preguntas dividiendo automáticamente en lotes de 450.
 *
 * Uso en PowerShell:
 *   $env:GOOGLE_APPLICATION_CREDENTIALS="C:\Users\alfar\OneDrive\Desktop\Proyectos\aplicacion-flutter\tools\service-account.json"
 *   node tools/seed_firestore.mjs
 */

import { readFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

const __dirname = dirname(fileURLToPath(import.meta.url));
const seedPath = resolve(__dirname, 'catalog_seed.json');
const MAX_BATCH_OPS = 450;

if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
  console.error(
    'Falta GOOGLE_APPLICATION_CREDENTIALS. Ejemplo en PowerShell:\n' +
      '  $env:GOOGLE_APPLICATION_CREDENTIALS="C:\\ruta\\service-account.json"\n' +
      '  node tools/seed_firestore.mjs',
  );
  process.exit(1);
}

initializeApp({
  credential: applicationDefault(),
});

const db = getFirestore();
const seed = JSON.parse(readFileSync(seedPath, 'utf8'));

async function commitInChunks(operations) {
  let committed = 0;
  for (let i = 0; i < operations.length; i += MAX_BATCH_OPS) {
    const chunk = operations.slice(i, i + MAX_BATCH_OPS);
    const batch = db.batch();
    for (const op of chunk) {
      batch.set(op.ref, op.data, { merge: true });
    }
    await batch.commit();
    committed += chunk.length;
  }
  return committed;
}

async function runSeed() {
  const operations = [];

  // 1. config/app
  operations.push({
    ref: db.collection('config').doc('app'),
    data: {
      ...seed.config,
      updatedAt: FieldValue.serverTimestamp(),
    },
  });

  // Contar preguntas activas por categoría para guardar questionCount exacto
  const activeQuestions = seed.questions.filter((q) => q.active !== false);
  const countsByCategory = {};
  for (const q of activeQuestions) {
    countsByCategory[q.categoryId] = (countsByCategory[q.categoryId] ?? 0) + 1;
  }

  // 2. categories/{id}
  for (const cat of seed.categories) {
    const { id, ...data } = cat;
    const questionCount =
      id === 'modo_mixto'
        ? activeQuestions.length
        : (countsByCategory[id] ?? 0);

    operations.push({
      ref: db.collection('categories').doc(id),
      data: {
        ...data,
        questionCount,
        updatedAt: FieldValue.serverTimestamp(),
      },
    });
  }

  // 3. questions/{id}
  for (const q of seed.questions) {
    const { id, ...data } = q;
    operations.push({
      ref: db.collection('questions').doc(id),
      data: {
        ...data,
        createdAt: FieldValue.serverTimestamp(),
      },
    });
  }

  const total = await commitInChunks(operations);
  console.log(
    `Carga completada (${total} escrituras): 1 config, ${seed.categories.length} categorías y ${seed.questions.length} preguntas subidas a Firestore.`,
  );
}

runSeed().catch((err) => {
  console.error('Error al subir el catálogo:', err);
  process.exit(1);
});
