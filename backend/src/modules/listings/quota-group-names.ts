/**
 * Tên nhóm hạn mức theo ngôn ngữ cho app.
 * - vi: tên admin đặt (QuotaGroup.name), giữ nguyên để admin đổi được.
 * - en: ghép từ tên tiếng Anh trong metadata danh mục: nhóm chứa trọn danh mục cha thì dùng tên danh mục cha,
 *   không thì dùng tên danh mục con; dòng khớp thuộc tính (VD part_type = car) dùng nhãn lựa chọn;
 *   danh mục con đã có dòng thuộc tính ở nhóm khác thì thêm "(other types)". Thiếu tên tiếng Anh thì null.
 */

type Text = Record<string, unknown> | string | null | undefined;
type Option = { value?: unknown; label?: Text };
type Attribute = { key?: unknown; options?: Option[] };
type Sub = { id?: unknown; name?: Text; attributes?: Attribute[] };
type Metadata = { name?: Text; attributes?: Attribute[]; subcategories?: Sub[] };

export type NameRule = { id: string; metadata: unknown };
export type NameMember = { subcategoryId: string; attributeKey: string; attributeValue: string };
export type NameGroup = { id: string; name: string; members: NameMember[] };

const english = (text: Text) => {
  if (typeof text === 'string') return null;
  const value = text?.en;
  return typeof value === 'string' && value.trim() ? value.trim() : null;
};

const metadataOf = (rule: NameRule): Metadata =>
  rule.metadata && typeof rule.metadata === 'object' ? (rule.metadata as Metadata) : {};

const subsOf = (rule: NameRule) => (Array.isArray(metadataOf(rule).subcategories) ? metadataOf(rule).subcategories! : []);

/** Tên vi / en của mọi nhóm, theo id nhóm */
export function quotaGroupNames(groups: NameGroup[], rules: NameRule[]) {
  const parentOf = new Map<string, NameRule>();
  for (const rule of rules) for (const sub of subsOf(rule)) if (typeof sub.id === 'string') parentOf.set(sub.id, rule);
  const subOf = (id: string) => subsOf(parentOf.get(id)!).find((sub) => sub.id === id);
  // Danh mục con có dòng khớp thuộc tính ở bất kỳ nhóm nào: dòng chung của nó là "các loại còn lại"
  const splitSubs = new Set(groups.flatMap((g) => g.members.filter((m) => m.attributeKey).map((m) => m.subcategoryId)));

  const englishName = (group: NameGroup) => {
    if (!group.members.length || group.members.some((m) => !parentOf.has(m.subcategoryId))) return null;
    const general = new Set(group.members.filter((m) => !m.attributeKey).map((m) => m.subcategoryId));
    const parts: (string | null)[] = [];
    const done = new Set<string>();
    for (const member of group.members) {
      if (done.has(member.subcategoryId + '|' + member.attributeKey + '|' + member.attributeValue)) continue;
      const parent = parentOf.get(member.subcategoryId)!;
      const siblings = subsOf(parent).map((sub) => sub.id as string);
      // Nhóm chứa trọn danh mục cha (không tách theo thuộc tính): một tên danh mục cha
      if (!member.attributeKey && siblings.every((id) => general.has(id) && !splitSubs.has(id))) {
        if (!done.has('parent|' + parent.id)) parts.push(english(metadataOf(parent).name));
        done.add('parent|' + parent.id);
        for (const id of siblings) done.add(id + '||');
        continue;
      }
      const sub = subOf(member.subcategoryId);
      if (member.attributeKey) {
        const attributes = [...(sub?.attributes ?? []), ...(metadataOf(parent).attributes ?? [])];
        const option = attributes.find((a) => a.key === member.attributeKey)?.options
          ?.find((o) => o.value === member.attributeValue);
        parts.push(english(option?.label));
      } else {
        const name = english(sub?.name);
        parts.push(name && splitSubs.has(member.subcategoryId) ? `${name} (other types)` : name);
      }
      done.add(member.subcategoryId + '|' + member.attributeKey + '|' + member.attributeValue);
    }
    return parts.every((part): part is string => !!part) ? [...new Set(parts)].join(' · ') : null;
  };

  return new Map(groups.map((group) => {
    const en = englishName(group);
    return [group.id, en ? { vi: group.name, en } : { vi: group.name }] as const;
  }));
}
