# VeltaraUI v2.3 · Prism Blue

Library antarmuka Luau untuk Roblox, dijalankan di client. Warna awal `#60B4FF`. Gem **Small** memakai area sentuh 56 × 56 px, dengan bentuk berlian yang sudah memperhitungkan rotasi. Gear membuka pilihan warna, ukuran Gem dan pengurangan animasi.

## Ikon 2.3

Buka **Interface → Icons** di demo untuk melihat 38 ikon bawaan. Ikon memakai kurva Path2D lokal pada grid 24 unit. Nama ikon tidak membedakan huruf kapital. Gunakan `Icon` saat membuat halaman, section, label, atau paragraf. Gunakan `rbxassetid://` dengan ID gambar yang diizinkan untuk ikon kustom berwarna mengikuti tema.

```luau
local icons = VeltaraUI.GetIcons()
print(table.concat(icons, ", "))
local page = window:CreatePage({Title = "Inventory", Icon = "Bag"})
local tab = page:CreateTab({Title = "Items"})
local section = tab:CreateSection({Title = "Rewards", Icon = "Gift"})
section:CreateLabel({Title = "Ready", Icon = "Check"})
```

Alias lama seperti `♫`, `✓`, `⚙` dan `i` memakai ikon baru. Gunakan `Star` untuk bintang Veltara, `Settings` untuk gear, dan `Dashboard` untuk grid empat kotak. Nama lain yang tidak dikenali tetap ditampilkan sebagai teks.

## Animasi 2.2

Animasi aktif secara default. Tombol merespons kursor dan sentuhan, indikator tab bergeser, dan panel mengikuti perubahan tinggi section serta dropdown. Saat jendela dikecilkan, posisinya mengikuti lokasi Gem terakhir. Seret slider untuk mengubah nilai langsung. Perubahan lewat `Set()` menggerakkan indikator dengan transisi singkat.

Untuk mematikan animasi, pilih **Gear → Reduced motion** atau berikan `ReduceMotion = true` ke `CreateWindow`. Nilai dan callback tidak menunggu animasi selesai. Bila perlu memeriksa tampilan akhir di tes, tunggu transisi selesai atau gunakan mode tersebut.

Jalankan `tests/Motion.luau` seperti smoke test di bawah, dengan ModuleScript bernama Motion. Pengujian ini mencakup perubahan arah saat animasi masih berjalan dan pemeriksaan posisi panel setelah dropdown ditutup.

## Tata letak dan navigasi

URL dan API v2 tetap sama. Jendela awal berukuran maksimal 860 × 620 px dan mengikuti area aman layar. Pada desktop, seret sudut kanan bawah untuk mengubah ukuran. Gunakan tombol di header untuk melipat sidebar, membuka notifikasi, mengatur tampilan, minimize, memperbesar jendela, atau menutup dengan konfirmasi. Sebagian tombol disembunyikan pada layar sempit. Pencarian sidebar mencocokkan nama halaman dan subtab.

- `CreateWindow` menerima opsi tambahan `Subtitle`, `Footer`, `FooterText`, dan `Transparency` (0–0.45). Contoh pemakaian ada di [galeri](Example.client.luau).
- `window:Notify("Judul", "Pesan")` menambahkan pesan ke kotak notifikasi lokal. Maksimal 12 pesan terakhir disimpan.
- Pada halaman dengan `Banner`, statistik dan Quick Jump tampil otomatis di atas section. Gunakan `Banner = { Title = "Home", Stats = false, QuickJump = false }` untuk tampilan yang lebih ringkas. Ganti statistik melalui `Stats = {{Title = "Level", Value = 10}, {Title = "Coins", Value = 500}}`. Data bawaan dihitung dari UI.
- `Column = 1` dan `Column = 2` tetap didukung. Pilihan tambahan adalah `"Left"` dan `"Right"`.

## Muat dari GitHub

Untuk runtime Luau client yang menyediakan `loadstring` dan `game:HttpGet`, gunakan salah satu contoh berikut. LocalScript Roblox Studio menggunakan `require` seperti di bagian pemasangan di bawah.

**Demo lengkap** — tampilkan jendela Prism Blue beserta semua contoh.

```luau
local window = loadstring(game:HttpGet("https://raw.githubusercontent.com/VeltaraHub/VeltaraUIv2/main/dist/VeltaraDemo.lua"))()
```

**Library** — buat tampilan sendiri. Memuat library saja belum menampilkan jendela.

```luau
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/VeltaraHub/VeltaraUIv2/main/dist/VeltaraUI.lua"))()
local window = UI:CreateWindow({Title = "VeltaraHub"})
local page = window:CreatePage({Title = "Display", Icon = "Display"})
local tab = page:CreateTab({Title = "HUD"})
local section = tab:CreateSection({Title = "Player"})
section:CreateToggle({Title = "Health bar", Default = true, Callback = print})
```

Lihat [QuickStart](examples/QuickStart.lua) dan [LoadDemo](examples/LoadDemo.lua) untuk pesan error saat pemuatan gagal. Pilih salah satu metode agar jendela tidak muncul dua kali. `main` mengikuti perubahan terbaru. Untuk versi tetap, ganti `main` di URL dengan SHA commit yang sudah kamu tinjau.

## Coba demo

1. Buka `dist/VeltaraDemo.rbxl` di Roblox Studio.
2. Tekan **Play / F5**. Dashboard terbuka. Pilih Event → Winter untuk mencoba dua kolom kontrol.
3. Klik minus untuk mengecilkan jendela. Seret Gem untuk memindahkannya. Ketuk Gem untuk membuka lagi. Demo juga memasang tombol Right Shift.
4. Buka Output untuk melihat nilai callback. Nama event, item, hadiah dan volume di demo hanya mengilustrasikan kontrol. Contoh tidak mengubah game atau mengirim permintaan ke server.

## Pasang pada proyek sendiri

1. Masukkan `dist/VeltaraUI.rbxm` ke ReplicatedStorage melalui Insert from File. Pastikan ModuleScript bernama VeltaraUI.
2. Untuk mencoba semua komponen, masukkan `dist/VeltaraDemo.rbxm` ke StarterPlayer → StarterPlayerScripts. Untuk UI sendiri, gunakan LocalScript seperti contoh di bawah sebagai pengganti demo.
3. Jika memilih sumber teks, salin `VeltaraUI.luau` dan `Example.client.luau` ke jenis skrip dan lokasi yang sama. Cukup pilih satu metode pemasangan.

```luau
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("VeltaraUI"))
local window = UI:CreateWindow({
    Title = "VELTARA  02",
    Accent = Color3.fromRGB(96, 180, 255),
    GemSize = "Small",
    ToggleKey = Enum.KeyCode.RightShift,
})
local page = window:CreatePage({Title = "Display", Group = "Game", Icon = "Display"})
local hud = page:CreateTab({Title = "HUD"})
local left = hud:CreateSection({Title = "Player", Column = 1})
local right = hud:CreateSection({Title = "Appearance", Column = 2})
local bar = left:CreateToggle({Title = "Health bar", Default = true, Callback = print})
right:CreateSlider({Title = "Scale", Min = 70, Max = 120, Step = 5, Default = 100, Suffix = "%", Callback = print})
left:CreateButton({Title = "Hide health bar", Callback = function() bar:Set(false) end})
```

## Referensi komponen

Semua metode berikut dipanggil dari section. Lihat `Example.client.luau` untuk contoh yang bisa langsung dijalankan.

| Metode | Opsi |
| --- | --- |
| CreateToggle | Title, Default boolean, Callback |
| CreateSlider | Title, Min, Max, Step, Suffix, Default angka, Callback |
| CreateDropdown | Title, Items berupa daftar string, Default string, Callback |
| CreateMultiDropdown | Title, Items, Default daftar string, Callback |
| CreateTextbox | Title, Placeholder, Default, Callback ketika fokus berpindah |
| CreateKeybind | Title, Default Enum.KeyCode, Callback saat diganti, OnPressed untuk keyboard |
| CreateColorPicker | Title, Colors berupa daftar Color3, Default, Callback. Pemilihan dari palet |
| CreateButton | Title, Callback tanpa argumen |
| CreateLabel | Title, teks biasa |
| CreateParagraph | Title, teks tebal yang membungkus |
| CreateDivider | Tanpa opsi |
| CreateImage | Image berupa ID gambar Roblox, Height dalam piksel |

- Kontrol nilai mendukung `Get()`, `Set(value)`, `Set(value, true)` untuk melewati callback, dan `SetVisible(boolean)`. Tambahkan Description untuk keterangan pada kontrol nilai.
- `window:SetAccent(Color3)`, `window:SetGemSize("Small" | "Medium" | "Large")`, `window:Minimize()`, `window:Restore()`, `window:Destroy()`.
- `page:Select()`, `tab:Select()`, `section:SetCollapsed(boolean)`. Section menerima Collapsed dan Column opsional. Urutan otomatis bergantian kiri dan kanan.
- Nama ikon bawaan tersedia melalui `VeltaraUI.GetIcons()`.
- Banner opsional hanya digunakan di halaman Dashboard pada demo. Berikan Banner = { Title = "...", Subtitle = "...", Image = "rbxassetid://..." } pada CreatePage.
- Logo bawaan adalah gambar V geometris dari elemen Roblox. Untuk logo asli, impor PNG transparan milikmu sebagai gambar Roblox milik proyek dan isi opsi Logo pada CreateWindow dengan ID gambar yang bisa diakses experience. Gunakan format `rbxassetid://123456789` dengan nomor milikmu. Tidak perlu mengunggah gambar untuk mencoba demo.
- Panel menggunakan ukuran area aman ScreenGui. Saat ruang isi kurang dari 452 px, section disusun satu kolom. Saat lebar jendela kurang dari 600 px, sidebar berubah menjadi baris navigasi horizontal yang bisa digulir. Area section bergulir terpisah. Header dan tab tetap terlihat.
- Nilai disimpan di memori selama jendela hidup. Tidak ada penyimpanan DataStore atau dependensi HTTP. Sediakan tombol alternatif untuk aksi keyboard di perangkat sentuh.

## Build dan pengujian

Jalankan `lune run build-web` untuk membuat dua file Lua mandiri dan loader. Jika repo berpindah, jalankan `lune run build-web OWNER/REPO main`. Jalankan `lune run tests/Web` untuk memeriksa loader dengan respons HTTP simulasi lokal.

Bila ingin membuat ulang paket dari source, tutup demo lalu jalankan `lune run build` di folder ini dengan Lune 0.11.2. Build menulis ulang tiga file dist dan memeriksa source setelah deserialisasi.

Untuk mengulang smoke test, masukkan `tests/Smoke.luau` sebagai ModuleScript bernama Smoke di ReplicatedStorage. Saat Play, jalankan dari Command Bar client:

```luau
local r = game:GetService("ReplicatedStorage")
print(require(r.Smoke)(require(r.VeltaraUI)))
```

Tes memakai enam ukuran root UI, memeriksa posisi kolom, batas horizontal, tinggi kanvas, perpindahan tab, kontrol, collapse, minimize, dan restore. Uji perangkat fisik tetap berguna untuk menilai kenyamanan sentuhan.
