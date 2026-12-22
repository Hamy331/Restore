import 'dotenv/config';
import { readdir, readFile } from 'node:fs/promises';
import path from 'node:path';
import { prisma } from '../src/lib/prisma.js';
import { audit } from '../src/common/audit/admin-audit.js';
import { AppError } from '../src/common/errors/app-error.js';
import { withQuotaTransaction } from '../src/features/commerce/index.js';
import { knowledgeBody, normalizeKnowledge } from '../src/features/content/content.validator.js';
import { configuredProvider } from '../src/features/ai/shared/gemini.provider.js';
import { chunkText } from '../src/features/ai/rag/services/chunking.service.js';
import { indexDocument } from '../src/features/ai/rag/services/rag.service.js';

// Nạp mọi file .md trong một thư mục vào kho tài liệu của trợ lý AI. Dòng đầu của file là tên tài liệu.
// Không có --apply thì chỉ in việc sẽ làm. Chạy lại được: trùng tên thì cập nhật, không đổi thì bỏ qua.
const apply = process.argv.includes('--apply');
const folder = process.argv.slice(2).find(arg => !arg.startsWith('--'));
const actor = 'system:knowledge-files';

try {
  if (!folder) throw new Error('Usage: tsx scripts/load-knowledge-files.ts <folder> [--apply]');
  const files = (await readdir(folder)).filter(name => name.endsWith('.md')).sort();
  const documents = await Promise.all(files.map(async file => {
    const content = (await readFile(path.join(folder, file), 'utf8')).replace(/\r\n/g, '\n').trim();
    return { file, ...knowledgeBody.parse({ title: content.split('\n')[0].replace(/^#+\s*/, ''), content, active: true }).data };
  }));
  if (new Set(documents.map(item => item.title)).size !== documents.length) throw new Error('Two files have the same title.');

  for (const { file, title, content } of documents) {
    const matches = await prisma.knowledgeDocument.findMany({ where: { title }, include: { aiIndex: true } });
    if (matches.length > 1) throw new Error(`Several documents are named "${title}". Keep one and run again.`);
    const existing = matches[0];
    const sameText = existing?.content === content;
    const ready = sameText && existing.active && existing.indexedText !== null && existing.aiIndex?.status === 'READY'
      && +existing.aiIndex.documentVersion! === +existing.updatedAt;
    const action = !existing ? 'create' : existing.active === false ? 'skip: turned off by an admin' : ready ? 'skip: unchanged' : sameText ? 'index' : 'update';
    console.log(JSON.stringify({ file, title, action, chunks: chunkText(title, content).length }));
    if (!apply || action.startsWith('skip')) continue;

    const data = { title, content, active: true, indexedText: normalizeKnowledge(title + '\n' + content), syncedAt: new Date() };
    const id = await withQuotaTransaction(async tx => {
      const saved = existing
        ? await tx.knowledgeDocument.update({ where: { id: existing.id, updatedAt: existing.updatedAt }, data })
        : await tx.knowledgeDocument.create({ data });
      await audit(tx, actor, existing ? 'UPDATE' : 'UPLOAD', 'KNOWLEDGE', saved.id, title);
      return saved.id;
    });
    const { chunks } = await indexDocument(actor, id, configuredProvider());
    console.log(JSON.stringify({ file, id, indexed: chunks }));
  }
} catch (error) {
  console.error(error instanceof AppError ? `${error.code}: ${error.message}` : error instanceof Error ? error.message : 'LOAD_FAILED');
  process.exitCode = 1;
} finally { await prisma.$disconnect(); }
