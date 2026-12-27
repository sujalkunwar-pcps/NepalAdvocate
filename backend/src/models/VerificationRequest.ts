export type VerificationStatus = 'PENDING' | 'APPROVED' | 'REJECTED';

import {
  db,
  VerificationRequestRecord,
  VerificationDocument,
} from './db';

const VERIFICATION_STORE_LIMIT = 5;

/**
 * verificationStore delegates to db.ts persistence so verification requests
 * survive server restarts (stored in database.json).
 */
export const verificationStore = {
  create(lawyerId: string): VerificationRequestRecord {
    const id = `ver_${Date.now()}`;
    const record: VerificationRequestRecord = {
      id,
      lawyerId,
      status: 'PENDING',
      submittedAt: new Date().toISOString(),
      documents: [],
    };
    return db.createVerificationRequest(record);
  },

  findById(id: string): VerificationRequestRecord | undefined {
    return db.findVerificationRequestById(id);
  },

  findByLawyerId(lawyerId: string): VerificationRequestRecord | undefined {
    const requests = db.findVerificationRequestsByLawyerId(lawyerId);
    if (requests.length === 0) return undefined;
    return requests[requests.length - 1];
  },

  findAll(): VerificationRequestRecord[] {
    return db.verificationRequests;
  },

  findByStatus(status: VerificationStatus): VerificationRequestRecord[] {
    return db.verificationRequests.filter((r) => r.status === status);
  },

  update(
    id: string,
    updates: Partial<
      Pick<
        VerificationRequestRecord,
        'status' | 'reviewedAt' | 'reviewedBy' | 'rejectionReason' | 'notes' | 'documents'
      >
    >,
  ): VerificationRequestRecord | undefined {
    return db.updateVerificationRequest(id, updates);
  },

  addDocument(
    lawyerId: string,
    document: VerificationDocument,
  ): VerificationRequestRecord | undefined {
    const record = this.findByLawyerId(lawyerId);
    if (!record) return undefined;
    if (!record.documents) record.documents = [];
    record.documents.push(document);
    return db.updateVerificationRequest(record.id, { documents: record.documents });
  },

  getDocument(lawyerId: string, docId: string): VerificationDocument | undefined {
    const record = this.findByLawyerId(lawyerId);
    if (!record || !record.documents) return undefined;
    return record.documents.find((d) => d.id === docId);
  },
};

export default verificationStore;
