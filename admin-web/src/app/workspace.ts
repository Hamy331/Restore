import { createContext, useContext } from 'react';

export type Workspace = {
  canOpen: (section: string) => boolean;
  /** Admin đang đăng nhập có quyền này (dùng cho tab trong một mục, như trang AI) */
  can: (permission: string) => boolean;
  openSection: (section: string, filter?: string) => void;
  filter: string;
};

export const WorkspaceContext = createContext<Workspace>({
  canOpen: () => false,
  can: () => false,
  openSection: () => {},
  filter: '',
});
export const useWorkspace = () => useContext(WorkspaceContext);
