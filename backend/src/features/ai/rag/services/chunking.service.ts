const MAX_CHUNK = 1500;
export const MAX_CHUNKS = 40;

/** Một mục của tài liệu. heading rỗng khi phần chữ đó không có đề mục. */
export type Section = { heading: string; body: string };

/** Đề mục là dòng ngắn đứng đầu một khối (sau dòng trống), không phải gạch đầu dòng hay câu trọn vẹn. */
function headingOf(line: string): string | undefined {
  const markdown = line.match(/^#{1,6}\s+(.+)$/)?.[1];
  if (markdown) return markdown.trim();
  return line.length <= 120 && !/^[-*•\d]/.test(line) && !/[.:;,!?}\]]$/.test(line) ? line : undefined;
}

function splitSections(title: string, content: string): Section[] {
  const sections: Section[] = [{ heading: '', body: '' }];
  let blockStart = true, firstLine = true;
  const lines = content.split(/\r?\n/).map(line => line.trimEnd());
  for (const [index, line] of lines.entries()) {
    if (!line) { blockStart = true; continue; }
    // Dòng đầu lặp lại tên tài liệu không phải là một mục. Admin có thể đặt tên ngắn hơn dòng này.
    const name = line.replace(/^#+\s+/, '');
    if (firstLine && (name.endsWith(title.trim()) || title.trim().endsWith(name))) { firstLine = false; continue; }
    firstLine = false;
    // Dòng ngắn đứng một mình là nội dung, không phải đề mục.
    const heading = line.startsWith('#') || (blockStart && lines[index + 1]) ? headingOf(line) : undefined;
    if (heading) sections.push({ heading, body: '' });
    else sections.at(-1)!.body += (sections.at(-1)!.body ? '\n' : '') + line;
    blockStart = false;
  }
  // Lời mở đầu ngắn (ngày cập nhật) đi cùng mục đầu tiên, không thành một đoạn gần như trống.
  const [intro, first] = sections;
  if (first && intro.body.length <= 200) {
    first.body = [intro.body, first.body].filter(Boolean).join('\n');
    sections.shift();
  }
  // Đề mục không có nội dung riêng (mục cha) được ghép vào mục sau, không bỏ chữ nào.
  return sections.flatMap((section, index) => {
    if (section.body || !section.heading) return section.body ? [section] : [];
    const next = sections[index + 1];
    if (!next) return [{ heading: '', body: section.heading }];
    next.body = [section.heading, next.body].filter(Boolean).join('\n');
    return [];
  });
}

/** Cắt ở cuối dòng. Dòng dài hơn giới hạn thì cắt ở cuối câu hoặc giữa hai từ. */
function splitBody(body: string, limit: number): string[] {
  const parts: string[] = [];
  let rest = body.trim();
  while (rest.length > limit) {
    const head = rest.slice(0, limit + 1);
    const cut = [head.lastIndexOf('\n'), head.lastIndexOf('. ') + 1, head.lastIndexOf(' ')].find(at => at >= limit / 3) ?? limit;
    parts.push(rest.slice(0, cut).trim());
    rest = rest.slice(cut).trim();
  }
  return rest ? [...parts, rest] : parts;
}

/** Mỗi đoạn nằm trọn trong một mục. Dòng đầu là "# đề mục" để đọc lại được tên mục khi trích nguồn. */
export function chunkText(title: string, content: string): string[] {
  const chunks = splitSections(title, content).flatMap(({ heading, body }) => {
    const prefix = heading ? `# ${heading}\n` : '';
    return splitBody(body, MAX_CHUNK - prefix.length).map(part => prefix + part);
  });
  // Tài liệu rất nhiều mục nhỏ (như danh mục sản phẩm): cắt theo độ dài để không vượt số đoạn cho phép.
  return chunks.length <= MAX_CHUNKS ? chunks : splitBody(content, MAX_CHUNK);
}

/** Đọc lại đề mục và nội dung từ một đoạn đã lưu. Đoạn lập chỉ mục trước đây không có đề mục. */
export function readChunk(text: string): Section {
  const match = text.match(/^# (.+)\n([\s\S]*)$/);
  return match ? { heading: match[1], body: match[2] } : { heading: '', body: text };
}
