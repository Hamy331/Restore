-- AiAction was meant to hold AI listing drafts awaiting confirmation; nothing writes to it any more.
-- DropForeignKey
ALTER TABLE "AiAction" DROP CONSTRAINT "AiAction_conversationId_fkey";

-- DropTable
DROP TABLE "AiAction";
