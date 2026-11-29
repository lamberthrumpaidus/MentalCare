"""Set iOS permission descriptions after running `flutter create --platforms=ios`."""
from pathlib import Path
import plistlib

p = Path(__file__).resolve().parent.parent / 'ios' / 'Runner' / 'Info.plist'
if not p.exists():
    print('Info.plist belum ada. Jalankan flutter create --platforms=ios . pada macOS.')
    raise SystemExit(0)
with p.open('rb') as f:
    data = plistlib.load(f)
data['NSCameraUsageDescription'] = 'MentalCare memerlukan kamera untuk memotret bukti pembayaran konseling.'
data['NSPhotoLibraryUsageDescription'] = 'MentalCare memerlukan galeri untuk memilih foto bukti pembayaran.'
with p.open('wb') as f:
    plistlib.dump(data, f, sort_keys=False)
print('Izin kamera dan galeri iOS sudah ditambahkan.')
