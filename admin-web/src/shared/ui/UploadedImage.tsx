import { useEffect, useState } from 'react';
import { Image } from 'antd';
import { Session, UploadArea, mediaSrc } from '../api/session';

const UPLOADED = /^\/api\/v1\/media\/(posters|covers|verifications|support)\/([^/?#]+)$/;

/** Ảnh poster / ảnh bìa / giấy phép kinh doanh / ảnh đính kèm hỗ trợ: file tải lên (/api/v1/media/...) tải qua session; ảnh mẫu trong app không xem được ở web */
export function UploadedImage({ session, path, alt, width = 200 }: { session: Session; path: string; alt: string; width?: number }) {
  const [src, setSrc] = useState<string>(),
    [failed, setFailed] = useState(false);
  useEffect(() => {
    let active = true;
    let release: (() => void) | undefined;
    setFailed(false);
    setSrc(undefined);
    const media = path.match(UPLOADED);
    if (media) {
      session
        .uploadedImage(media[1] as UploadArea, media[2])
        .then((image) => {
          if (!active) return;
          const shown = mediaSrc(image);
          release = shown.release;
          setSrc(shown.src);
        })
        .catch(() => {
          if (active) setFailed(true);
        });
    } else if (/^https?:\/\//i.test(path)) setSrc(path);
    else setFailed(true);
    return () => {
      active = false;
      release?.();
    };
  }, [session, path]);
  if (failed) return <span className="muted">{path.startsWith('assets/') ? 'Ảnh mẫu trong app' : 'Không tải được ảnh'}</span>;
  return src ? <Image width={width} src={src} alt={alt} onError={() => setFailed(true)} /> : <span>Đang tải ảnh…</span>;
}
