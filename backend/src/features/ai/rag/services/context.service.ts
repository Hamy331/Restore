import type { Source } from '../../shared/ai.type.js';
import { readChunk } from './chunking.service.js';

/** Sources are built from server records, never from model-provided links. */
export function buildContext(chunks: Array<{ id: string; documentId: string; document: { title: string }; text: string }>): Source[] {
  return chunks.map((chunk) => {
    const { heading, body } = readChunk(chunk.text);
    return { id: chunk.id, documentId: chunk.documentId, title: chunk.document.title, ...(heading ? { section: heading } : {}), text: body };
  });
}
