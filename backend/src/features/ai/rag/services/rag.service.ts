import * as repository from '../repositories/rag.repository.js';

export { indexDocument } from './indexing.service.js';
export { retrieve } from './retrieval.service.js';

export const indexStatus = (documentId: string) => repository.indexStatus(documentId);
