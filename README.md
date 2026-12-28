# VeltaraUI v3.0.0 · Prism Blue

Library antarmuka Luau untuk Roblox, dijalankan di client. Warna awal `#60B4FF`. Gem **Small** memakai area sentuh 56 × 56 px, dengan bentuk berlian yang sudah memperhitungkan rotasi. Gear membuka pilihan warna, ukuran Gem dan pengurangan animasi.

[Demo Luau](Example.client.luau) · [Referensi interaktif](docs/index.html) · [Pasang di Studio](#pasang-pada-proyek-sendiri) · [Profil](#profil-cadangan-dan-json)

Untuk membuka referensi offline, unduh repo lalu buka `docs/index.html` di browser. Di demo Roblox, coba **Display → Sliders**, **Interface → Library**, atau **Dashboard → Show FPS widget**.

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

## Panduan v3.0

URL `main/dist` dan API VeltaraUI v2 tetap sama. Pengguna lama yang menyimpan salinan lokal atau memakai URL commit tertentu perlu memperbarui salinannya. Jika memakai DataStore, perbarui juga script server untuk dukungan profil dan cadangan.

### Slider dan tampilan mini

Tambahkan contoh ini setelah membuat `window` dan `section` pada contoh Library. Opsi `Style` pada kontrol mengalahkan pilihan umum di **Gear → Layout → Slider style**.

```luau
window:SetSliderStyle("Ticks")
section:CreateSlider({
    Title = "Balance", Style = "Center", Min = -50, Max = 50,
    Step = 1, Default = 0, Flag = "audio.balance",
})
local timeRange = section:CreateRangeSlider({
    Title = "Time", Style = "Fill", Min = 0, Max = 2, Step = 0.05,
    Default = {0.35, 1.5}, Suffix = " s", Flag = "timer.range",
    Callback = function(v) print(v[1], v[2]) end,
})
timeRange:Set({0.4, 1.2})
section:CreateButton({Title = "Show FPS widget", Callback = function()
    window:SetMinimizeMode("Widget")
    window:Minimize()
end})
```

| Opsi `CreateWindow` | Nilai dan fungsi |
| --- | --- |
| `SliderStyle` | `Classic` bawaan, `Fill` untuk batang tebal, `Ticks` untuk skala, `Center` untuk garis dari nol atau titik tengah, `Minimal` untuk garis tipis. Angka dapat diketik. |
| `MinimizeMode` | `Gem` bawaan, `Logo`, `Bar`, atau `Widget`. **Gear → Mini** mengganti mode. Widget hanya menampilkan **Veltara** dan FPS langsung. Ketuk untuk membuka kembali. |
| `WidgetScale`, `WidgetTransparency` | Skala 0,75–1,5 dan transparansi 0–0,65. Nilai awal 1 dan 0,06. `WidgetAutoHide = true` meredupkan widget setelah tiga detik diam. |
| `Density`, `CornerStyle` | `Compact` bawaan, `Comfortable` atau `Spacious`. Sudut `Sharp`, `Soft` bawaan, atau `Rounded`. Gunakan `SetDensity` dan `SetCornerStyle` pada window. |
| `AnimationPreset` | `Instant`, `Snappy`, `Smooth` atau `Relaxed`. Ubah lewat `window:SetAnimationPreset("Smooth")`. |

### Command Palette dan pintasan

- **Ctrl+K**, **Gear → General → Command palette** atau `window:OpenPalette()` membuka pencarian dengan pencocokan sebagian dan riwayat sesi. Gunakan ↑/↓ dan Enter untuk menjalankan aksi, atau pilih **›** untuk pindah ke kontrolnya. Esc menutup panel. `OpenSearch()` tetap tersedia.
- Klik kanan atau tahan kontrol di layar sentuh untuk membuka menu konteks. Opsi bergantung pada kontrol, termasuk deskripsi, pintasan, penyalinan dan reset. `ContextMenu = false` menonaktifkan menu di window atau kontrol. `Copyable = false` menyembunyikan aksi salin nilai.
- Buka **Gear → General → Manage shortcuts** atau `window:OpenKeybinds()`. Gunakan `window:SetBinding(toggle, "Ctrl+G")`, `"MouseButton3"` atau `nil` untuk melepas. Cek hasil `ok, pesan` untuk konflik. Ctrl+K dicadangkan. `GetBindingConflicts()`, `ResetBindings()` dan `SetKeybindList(true)` tersedia pada window. Daftar pintasan hanya tampil di jendela utama.

### Dropdown dan kontrol yang saling terhubung

```luau
local advanced = section:CreateCheckbox({Title = "Advanced", Default = true, Flag = "hud.advanced"})
local limit = section:CreateNumberStepper({
    Title = "Frame limit", Min = 20, Max = 120, Step = 5, Default = 60,
    Flag = "hud.limit", PreviousFlags = {"old.limit"},
})
local link = limit:VisibleWhen(advanced, true)
section:CreateMultiDropdown({
    Title = "Layers", SelectedFirst = true, MaxSelection = 2,
    Items = {
        {Value = "world", Title = "World", Group = "Game", Icon = "Display"},
        {Value = "hud", Title = "HUD", Group = "Game", Description = "Show overlay"},
        {Value = "debug", Title = "Debug", Group = "Tools", Disabled = true},
    },
    Default = {"world"}, Flag = "hud.layers",
})
window:SetValues({["hud.limit"] = 75}, true)
-- link:Disconnect() menghentikan hubungan visibilitas.
```

Gunakan string biasa atau item dengan `Value` unik. Callback menerima nilai, bukan judul. Pencarian mencakup grup dan deskripsi. Daftar panjang hanya merender baris sekitar area yang terlihat. Aksi **Select all**, **Clear**, dan **Invert** berlaku pada hasil yang bisa dipilih. `BulkActions = false` menyembunyikan aksi massal.

| Operasi | API |
| --- | --- |
| Mengakses nilai | `window:GetControl(flag)`, `window:GetValues()`, dan `window:SetValues(map, silent)` memakai kontrol dengan `Flag`. `window:Batch(function(w) ... end)` menggabungkan pembaruan tampilan. |
| Menghubungkan kontrol | `target:BindTo(source, transform)` atau `target:VisibleWhen(source, nilaiAtauFungsi)`. Sumber berupa kontrol atau nama flag. Panggil `:Disconnect()` pada hasilnya untuk melepas hubungan. |
| Status | `control:SetDisabled(true)`, `control:SetLoading(true)`, `control:SetError("Cek nilai")`. Gunakan `false` atau `SetError(nil)` untuk membersihkan status. `control:Destroy()` menghapus kontrol. |
| Struktur | `page:SetBadge("New")`, `section:SetVisible(false)`, `section:VisibleWhen(advanced, true)`. `:Reset(silent)` berlaku pada kontrol, section, tab, halaman dan window. `window:Undo()` membatalkan perubahan nilai yang tercatat. |

### Tampilan dan interaksi

Prism Blue dan Gem Small tetap menjadi pilihan awal. Saat mengubah nilai, UI memperbarui kontrol terkait di tempat sehingga kolom input lain tetap bisa dipakai. Perubahan struktur, ukuran, atau tema masih dapat membuat ulang elemen tampilan.

- **Section** menggunakan `Style = "Default"` untuk kartu dengan garis tepi, `"Subtle"` untuk latar tipis tanpa garis tepi, atau `"Flat"` untuk latar transparan. Atur `SectionStyle` di `CreateWindow` untuk seluruh jendela. Pilihan `Style` pada masing-masing section diutamakan.
- **Gem** bisa diseret bebas. Aktifkan `GemSnap = true` agar Gem merapat ke sisi layar terdekat setelah dilepas. Opsi ini mati secara default. Posisi setelah diseret disimpan relatif terhadap area layar melalui config. Gunakan `RememberGemPosition = false` untuk mengabaikan posisi tersimpan. Pemulihan otomatis saat rejoin memerlukan penyimpanan persisten.
- **Gerakan** mengikuti posisi terakhir saat kamu membalik transisi minimize atau restore. Gunakan **Gear → General → Reduce motion** atau `ReduceMotion = true` untuk langsung menampilkan keadaan akhir.
- **Toast** bisa ditutup dengan menggeser notifikasi ke samping pada layar sentuh. Notifikasi tetap tercatat di kotak masuk.

### Dashboard dan layout

Contoh ini memakai `UI` dari loader GitHub atau `require` Roblox Studio. Gunakan salah satunya. Pada layar kecil, layout otomatis menyesuaikan jumlah kolom.

```luau
local window = UI:CreateWindow({
    Title = "VeltaraHub", ConfigId = "VeltaraHub", Theme = "Prism",
    GemSnap = true, RememberGemPosition = true, SectionStyle = "Default",
    Skeleton = true, ToggleKey = Enum.KeyCode.RightShift,
    UIScale = 1, SidebarWidth = 190, AnimationSpeed = 1, Font = "Gotham",
})
local home = window:CreatePage({
    Title = "Dashboard", Icon = "Dashboard",
    Banner = {
        Title = "Welcome", LiveStats = true,
        Changelog = {"Added profiles", "Added keyboard controls"},
        Credits = {"VeltaraHub"},
        -- DiscordInvite = "KODE_UNDANGAN",
    },
})
local overview = home:CreateTab({Title = "Overview", Columns = 2})
local summary = overview:CreateSection({Title = "Session", FullWidth = true})
local left = overview:CreateSection({Title = "Display", Column = 1, Style = "Subtle"})
local right = overview:CreateSection({Title = "Actions", Column = 2, Style = "Flat"})
local status = summary:CreateBadge({Title = "State", Text = "Ready"})
local progress = summary:CreateProgress({Title = "Loading", Min = 0, Max = 100, Value = 40})
left:CreateSegmented({Title = "Quality", Items = {"Low", "Mid", "High"}, Default = "Mid", Callback = print})
right:CreateButton({Title = "Finish", Callback = function()
    progress:Set(100)
    status:SetText("Done")
end})
```

- `Banner.LiveStats` menampilkan FPS, ping, durasi sesi dan versi. `Changelog` dan `Credits` menerima teks atau daftar teks. `DiscordInvite` menampilkan kode undangan sebagai tautan yang bisa disalin secara manual. Library tidak bergabung ke server Discord.
- `Columns = 1` memaksa satu kolom di tab. `FullWidth = true` membuat section membentang di kedua kolom. `window:SetSidebarCollapsed(true)` melipat sidebar. `window:SetTitle("Nama")` memperbarui judul.
- Pilih `Skeleton = true` untuk animasi kerangka saat membuka UI atau `Loading = true` untuk logo. `ReduceMotion = true` melewati animasi masuk. `window:SetToggleKey(Enum.KeyCode.RightShift)` mengganti shortcut. Gunakan `nil` untuk melepasnya. Periksa hasil `false` bila tombol sudah digunakan.

### Kontrol dinamis

Lanjutkan contoh sebelumnya. Gunakan `Flag` yang stabil untuk menghubungkan kontrol dengan profil.

```luau
local enabled = left:AddToggle({Name = "Effects", CurrentValue = true, Flag = "hud.effects"})
local opacity = left:AddSlider({Name = "Opacity", Range = {0, 100}, Increment = 5, Default = 80})
local mode = right:CreateDropdown({
    Title = "Preset", Items = {"Auto", "Manual"}, AllowNull = true,
    Searchable = true, MaxVisible = 5, Callback = print,
})
mode:Refresh({"Auto", "Manual", "Cinema"})
local listener = enabled:OnChanged(function(value)
    opacity:SetVisible(value)
end)
local action = right:CreateButton({Title = "Toggle effects", Callback = function() enabled:Toggle() end})
action:SetLocked(true, "Unavailable")
action:SetLocked(false)
-- action:Fire() memanggil tombol lewat kode
-- listener:Disconnect() menghentikan listener
```

| Kontrol | Cara pakai |
| --- | --- |
| Toggle dan Button | `Locked = true` atau `SetLocked(true, alasan)` untuk mengunci interaksi. `Toggle()` membalik nilai dan `Fire()` menjalankan tombol. |
| Label dan Paragraph | `SetTitle(teks)`, `SetDescription(teks)`, `label:SetText(teks)`, `label:SetColor(warna)` dan `paragraph:SetContent(teks)`. |
| Slider | Klik angka untuk mengetik nilai. Nilai disesuaikan dengan batas dan `Step`. |
| Dropdown | `Refresh(items)` mempertahankan pilihan yang masih tersedia. `Refresh(items, true)` mereset pilihan. `AllowNull = true` mengizinkan pilihan tunggal kosong. `Searchable = false` menyembunyikan pencarian. `MaxVisible` bawaan 7 sebelum scroll. |
| Textbox | `Numeric = true` membatasi input angka. Nilainya tetap string. `Finished = false` mengirim perubahan ketika mengetik. |
| ColorPicker | HSV, HEX, RGB 0–255 dan enam warna terakhir per jendela. Dengan `AllowAlpha = true`, callback menerima `(color, alpha)` dengan 0 transparan dan 1 pekat. Gunakan `GetAlpha()`, `SetAlpha(0.5)` atau `Set(color, false, 0.5)`. |
| Keybind | Tanpa `Mode`, perilaku lama tetap berlaku. Dengan `Mode = "Hold"`, `"Toggle"` atau `"Always"`, `Callback(active, key)` menerima status, `ChangedCallback(key)` menerima perubahan tombol, dan `GetState()` membaca status. |
| Badge, Progress, Segmented | `CreateStatusBadge`, `CreateProgressBar` dan `CreateSegmentedControl` juga diterima. Badge dan progress tidak disimpan ke profil. |

### Notifikasi dan dialog

```luau
window:Dialog({
    Title = "Set opacity", Description = "Set opacity to 50%?",
    Buttons = {
        {Title = "Cancel"},
        {Title = "Apply", Callback = function()
            opacity:Set(50)
            window:Notify({Type = "Success", Icon = "Check", Title = "Display", Message = "Opacity updated"})
        end},
    },
})
```

Toast menerima `Type` berupa `Info`, `Success`, `Warning`, `Error` atau `Accent`. `Color` dan `Icon` mengganti nilai bawaan. Objek dialog maupun toast bisa ditutup dengan `.Dismiss()`.

### Tema, font dan ikon

`UI.GetThemes()` menampilkan daftar tema. Bawaan mencakup Prism, Midnight, Lagoon, Ember, Arctic (terang), Amethyst, Sakura, Obsidian, Aurora dan Crimson. Daftarkan tema kustom **sebelum** memuat profil yang memakainya.

```luau
UI:RegisterTheme("Ocean", {
    Accent = Color3.fromRGB(90, 210, 255),
    Background = Color3.fromRGB(10, 18, 30),
    Panel = Color3.fromRGB(19, 32, 46),
    -- Text, Muted dan Border juga menerima Color3
})
-- UI:RegisterIcon("MyLogo", "rbxassetid://123456789")
-- UI:RegisterIcons({MyLogo = 123456789})
window:SetTheme("Ocean")
window:SetFont("Gotham")
window:SetScale(1)
window:SetAnimationSpeed(1)
window:SetSidebarWidth(180)
```

Font yang tersedia adalah Gotham, SourceSans, Roboto dan Code. Rentang skala 0,75–1,4, kecepatan animasi 0,5–2, dan lebar sidebar 128–280 px. Layar sempit bisa membatasi ukuran aktual. `window:SetSidebarWidth(nil)` mengembalikan lebar otomatis.

### Kompatibilitas dan event

- `AddPage`, `AddTab`, `AddSection` dan `AddToggle` tersedia di samping metode `Create*`. Gunakan `window:CreateTab(...)` untuk membuat halaman dengan satu tab. Kontrol yang dibuat langsung dari tab masuk ke section otomatis. `CreateInput` dan `CreateTextBox` adalah alias `CreateTextbox`.
- Opsi alternatif mencakup `Name`, `CurrentValue`, `Range`, `Increment`, `Options` atau `Values`, `CurrentOption`, `Multi` dan `CurrentBind`. `GetValue()` dan `SetValue(...)` setara dengan `Get()` dan `Set(...)`. Ini dukungan alias terpilih, tanpa jaminan kompatibilitas penuh dengan library lain.
- Callback kontrol dilindungi `pcall`. Periksa Output bila ada peringatan. `window:Track(connection)` melepas koneksi saat jendela dihancurkan. Pakai `window:Track(connection, true)` untuk koneksi yang hanya berlaku sampai render ulang. Statistik langsung mengikuti siklus ini.

## Navigasi dan interaksi

Script v2 lama tetap memakai URL dan pemanggilan yang sama. Dropdown, pemilih warna, dan notifikasi langsung memakai tampilan baru. Tab horizontal tetap di tengah, dengan dua kolom section bila ruang mencukupi.

- **Dropdown** membuka panel mengambang. Ketik untuk menyaring pilihan tanpa menggeser section di bawahnya. Pilihan tunggal menutup panel. Pada multi-select, setiap ketukan langsung mengubah nilai dan **Done** menutup panel.
- **Color picker** mendukung seret pada bidang saturasi dan kecerahan, penggeser hue, palet `Colors`, dan input enam digit HEX seperti `#60B4FF`. **Apply** mengirim `Color3` ke callback. **Cancel** membuang pratinjau.
- **Toast** masuk dan keluar dengan animasi serta indikator sisa waktu. Durasi bawaan 4 detik, dengan rentang 0,5–60 detik. Maksimal tiga toast tampil sekaligus. Gunakan `toast.Dismiss()` untuk menutup lebih awal.
- **Pencarian global** tersedia lewat sidebar, **Ctrl+K**, **Gear → General → Command palette**, atau `window:OpenSearch()`. Cari judul halaman, tab, section, atau kontrol. Pilih hasil untuk membuka lokasi terkait.
- **Keybind toggle** dapat diatur lewat tombol kecil di samping sakelar pada perangkat berkeyboard. Backspace menghapus pintasan dan Esc membatalkan pengeditan. Gunakan `Keybind = false` untuk menyembunyikan tombol. Hindari tombol yang sudah digunakan oleh `ToggleKey`.
- **Tooltip** muncul saat kursor berhenti di kontrol dengan opsi `Tooltip`. Atur jeda dalam detik memakai `TooltipDelay` di `CreateWindow` (bawaan 0,48). Pakai `Description` untuk informasi penting di layar sentuh.
- **Tampilan** menerima opsi `Loading = true` untuk animasi logo saat membuka jendela, `Theme`, `Blur` untuk memburamkan dunia 3D, dan `Transparency` (0–0,45). Gear menyediakan pengaturan tema, blur dan transparansi. `window:SetTheme("Lagoon")` juga mengganti aksen. Panggil `window:SetAccent(...)` sesudahnya untuk memilih warna sendiri. Gunakan `window:SetBlur(true)` dan `window:SetTransparency(0.1)` untuk memperbarui tampilan lewat kode.

Tambahkan contoh ini setelah membuat `window` dan `section` pada contoh **Library** di atas.

```luau
local radar = section:CreateToggle({
    Title = "Radar", Flag = "hud.radar", Tooltip = "Show nearby markers",
    Keybind = Enum.KeyCode.R, Callback = print,
})
print(radar:GetKeybind())
radar:SetKeybind(Enum.KeyCode.G) -- Gunakan nil untuk menghapus pintasan
section:CreateDropdown({Title = "Mode", Items = {"Classic", "Minimal", "Detailed"}, Callback = print})
section:CreateColorPicker({
    Title = "Accent", Default = Color3.fromRGB(96, 180, 255),
    Callback = function(color) window:SetAccent(color) end,
})
local toast = window:Notify({Title = "HUD", Message = "Radar ready", Duration = 3})
```

## Autosave dan autoload saat rejoin

Otomatis aktif bila tersedia penyimpanan. Jalankan kembali script saat rejoin. Buat semua kontrol sebelum yield pertama supaya nilai dapat diterapkan setelah registrasi. Gunakan `ConfigId` yang stabil untuk setiap window. Jika tidak diisi, identitas mengikuti judul. Callback dipanggil untuk nilai yang berubah saat pemulihan. Gunakan `SilentLoad = true` untuk memulihkan UI tanpa menjalankan callback.

```luau
local window = UI:CreateWindow({
    Title = "VeltaraHub",
    ConfigId = "VeltaraHub",
    AutoSave = true, -- false untuk menonaktifkan simpan dan muat otomatis
})
```

Lihat status di **Gear → General → Configs** atau `window:GetConfigStatus()` setelah inisialisasi.

- **Local file** tersedia di runtime dengan `isfile`, `readfile`, dan `writefile`. File JSON lokal terpisah per GameId, UserId, dan ConfigId. Gunakan perangkat serta folder penyimpanan yang sama. Jangan simpan rahasia.
- **DataStore** untuk experience milikmu. Masukkan `dist/VeltaraPreferences.rbxm` ke **ServerScriptService** satu kali. Sesuaikan tabel `slots` di Script bila memakai ConfigId selain PrismGallery, VeltaraHub atau VeltaraUI. Backend ini diprioritaskan jika terpasang. Simpan preferensi UI saja. Server menerima data dari client, jadi jangan jadikan nilai preferensi sebagai sumber kebenaran untuk izin, uang, atau progres game. Cache ditulis setiap 15 detik jika berubah, saat keluar, dan ketika server ditutup. Ikuti [panduan DataStore Roblox](https://create.roblox.com/docs/cloud-services/data-stores) untuk uji pada experience terpisah.
- **Session** berarti tidak ada backend permanen. LocalScript standar memerlukan script server tadi. Demo Studio tidak menyertakan server secara otomatis.
- **Load failed / Load timeout** menghentikan autosave agar data lama tidak tertimpa. **Save failed** berarti penyimpanan gagal. Maksimal 100.000 byte per snapshot. `window:FlushConfig()` mengirim perubahan tertunda ke backend. Perubahan cepat digabungkan dalam interval 0,3 detik, sehingga putus koneksi mendadak dapat kehilangan perubahan terakhir.

Jika tidak ada profil autoload pilihan, library memuat keadaan aktif terakhir. Untuk selalu memulai dengan profil tertentu, gunakan `window:SetAutoLoad("Main")` setelah menyimpan profil Main. Autosave tetap mencatat perubahan keadaan aktif. Perbarui profil bernama dengan `SaveConfig("Main")` secara eksplisit. `SetAutoLoad(nil)` kembali ke keadaan aktif terakhir.

### Profil, cadangan dan JSON

Buka **Gear → General → Configs** atau panggil `window:OpenConfigs()`. Tunggu penyimpanan selesai diinisialisasi sebelum mengelola profil. Gunakan tombol atau dialog setelah jendela terbuka. Profil bernama ikut tersimpan bila backend tersedia. Pada mode Session atau Off, profil hanya tersedia selama sesi. Data aktif v2.4 tetap dapat dimuat.

- Maksimal 20 profil. Nama 1–40 byte, tanpa karakter kontrol dan tidak boleh hanya spasi. Batas 100.000 byte per snapshot, 400.000 byte untuk kumpulan profil dengan cadangan, dan 500.000 byte untuk seluruh data.
- `window:DuplicateConfig("Main", "Practice")` menyalin profil. `window:RenameConfig("Practice", "Solo")` mengganti nama. Nama tujuan harus baru. `window:GetAutoLoad()` menunjukkan profil pilihan atau nil.
- `window:BackupConfig("Main")` menyimpan satu salinan. Menimpa profil dengan nilai berbeda juga mencadangkan versi sebelumnya. `window:RestoreBackup("Main", true)` menerapkan cadangan tanpa callback dan menukar kedua versi. Menghapus profil juga menghapus cadangannya.
- `window:RecoverConfig(true)` mencoba memulihkan seluruh data dari salinan sebelumnya bila tersedia, termasuk file lokal `.bak`. `ExportConfig()` dan `ImportConfig(json)` bekerja pada keadaan aktif saja.
- Untuk penyimpanan sendiri, berikan `ConfigStorage = {Name = "Custom", Read = read, Write = write}` di `CreateWindow`. Backend ini diprioritaskan. `read(id)` mengembalikan JSON atau nil jika belum ada data. `write(id, json)` mengembalikan false atau melempar error bila gagal. Tambahkan `ReadBackup(id)` dan `SaveBackup(id, json)` untuk pemulihan.

- `window:GetConfigInfo(name)` mengembalikan `SavedAt` (waktu Unix), `Active`, dan `AutoLoad`. `CompareConfigs("Main", "Solo")` mengembalikan daftar perbedaan `Key`, `Before`, `After` atau `nil, pesan`.
- `GetConfigHistory(name)` memuat hingga lima versi sebelumnya, terbaru lebih dulu. `RestoreVersion(name, 1, true)` menerapkan dan menyimpan kembali versi sebelumnya tanpa callback. Versi tertua dilepas lebih dulu saat mendekati batas gabungan 400.000 byte.
- `GetAutoSave()` memeriksa status. `SetAutoSave(false)` menjeda autosave untuk sesi ini pada backend yang sudah aktif. Gunakan `true` untuk melanjutkan.
- Untuk migrasi, beri kontrol `PreviousFlags = {"old.limit"}` di samping `Flag = "hud.limit"`. Saat kunci baru belum ada, pemuat mencari kunci lama sesuai urutan. Pertahankan tipe nilai yang sesuai.

Preset mencakup nilai kontrol, pintasan toggle, tema, aksen, ukuran Gem, pengurangan animasi, blur, transparansi, skala, kecepatan animasi, font, lebar sidebar dan shortcut jendela. Beri setiap kontrol `Flag` unik yang stabil agar preset tetap cocok setelah judul berubah. Tanpa `Flag`, kunci dibuat dari jalur judul dan jenis kontrol. Gunakan `Save = false` untuk mengecualikan kontrol. Textbox hanya ikut jika diberi `Save = true`. Isi JSON dapat dibaca langsung, jadi hindari menyimpan data rahasia.

```luau
-- Jalankan setelah semua kontrol dibuat.
local ok, err = window:SaveConfig("Main")
if not ok then warn(err) return end
print(window:ListConfigs())
local json = window:ExportConfig()
local loaded, reason = window:LoadConfig("Main", true)
if not loaded then warn(reason) end
local imported, problem = window:ImportConfig(json, true)
if not imported then warn(problem) end
-- window:DeleteConfig("Main") menghapus preset dan cadangannya.
```

Argumen kedua `true` pada `LoadConfig` dan `ImportConfig` melewati callback kontrol. Abaikan argumen itu bila aplikasi perlu menerapkan perubahan lewat callback.

## Ikon

Buka **Interface → Icons** di demo untuk melihat 38 ikon bawaan. Ikon memakai kurva Path2D lokal pada grid 24 unit. Nama ikon tidak membedakan huruf kapital. Gunakan `Icon` saat membuat halaman, section, label, atau paragraf. Gunakan `rbxassetid://` dengan ID gambar yang diizinkan untuk ikon kustom berwarna mengikuti tema.

```luau
local icons = UI.GetIcons()
print(table.concat(icons, ", "))
local page = window:CreatePage({Title = "Inventory", Icon = "Bag"})
local tab = page:CreateTab({Title = "Items"})
local section = tab:CreateSection({Title = "Rewards", Icon = "Gift"})
section:CreateLabel({Title = "Ready", Icon = "Check"})
```

Alias lama seperti `♫`, `✓`, `⚙` dan `i` memakai ikon baru. Gunakan `Star` untuk bintang Veltara, `Settings` untuk gear, dan `Dashboard` untuk grid empat kotak. Nama lain yang tidak dikenali tetap ditampilkan sebagai teks.

## Animasi

Animasi aktif secara default. Tombol merespons kursor dan sentuhan, indikator tab bergeser, dan panel mengikuti perubahan tinggi section. Saat jendela dikecilkan, posisinya mengikuti lokasi Gem terakhir. Seret slider untuk mengubah nilai langsung. Perubahan lewat `Set()` menggerakkan indikator dengan transisi singkat.

Untuk mematikan animasi, pilih **Gear → General → Reduce motion** atau berikan `ReduceMotion = true` ke `CreateWindow`. Nilai dan callback tidak menunggu animasi selesai. Bila perlu memeriksa tampilan akhir di tes, tunggu transisi selesai atau gunakan mode tersebut.

Jalankan `tests/Motion.luau` seperti smoke test di bawah, dengan ModuleScript bernama Motion. Pengujian ini mencakup perubahan arah saat animasi masih berjalan dan pemeriksaan posisi panel setelah dropdown ditutup.

## Tata letak dan navigasi

Jendela awal berukuran maksimal 860 × 620 px dan mengikuti area aman layar. Pada desktop, seret sudut kanan bawah untuk mengubah ukuran. Gunakan tombol di header untuk melipat sidebar, membuka notifikasi, mengatur tampilan, minimize, memperbesar jendela, atau menutup dengan konfirmasi. Sebagian tombol disembunyikan pada layar sempit.

- `CreateWindow` menerima opsi tambahan `Subtitle`, `Footer`, `FooterText`, dan `Transparency` (0–0.45). Contoh pemakaian ada di [galeri](Example.client.luau).
- `window:Notify("Judul", "Pesan", 4)` menampilkan toast dan menambahkan pesan ke kotak notifikasi lokal. Durasi opsional. Maksimal 12 pesan terakhir disimpan.
- Pada halaman dengan `Banner`, statistik dan Quick Jump tampil otomatis di atas section. Gunakan `Banner = { Title = "Home", Stats = false, QuickJump = false }` untuk tampilan yang lebih ringkas. Ganti statistik melalui `Stats = {{Title = "Level", Value = 10}, {Title = "Coins", Value = 500}}`. Data bawaan dihitung dari UI.
- `Column = 1` dan `Column = 2` tetap didukung. Pilihan tambahan adalah `"Left"` dan `"Right"`.

## Coba demo

1. Buka `dist/VeltaraDemo.rbxl` di Roblox Studio.
2. Tekan **Play / F5**. Dashboard terbuka. Pilih Event → Winter untuk mencoba dua kolom kontrol.
3. Klik minus untuk mengecilkan jendela. Seret Gem untuk memindahkannya. Ketuk Gem untuk membuka lagi. Demo juga memasang tombol Right Shift.
4. Buka Output untuk melihat nilai callback. Nama event, item, hadiah dan volume di demo hanya mengilustrasikan kontrol. Jika backend dipasang, demo dapat mengirim preferensi ke server.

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
| CreateToggle | Title, Default boolean, Keybind berupa Enum.KeyCode atau false, Callback |
| CreateSlider, CreateNumberStepper | Title, Min, Max, Step, Suffix, Default angka, Callback. Slider menerima Style. |
| CreateRangeSlider | Title, Min, Max, Step, Suffix, Style, Default berupa pasangan angka, Callback |
| CreateCheckbox, CreateRadioGroup | Default boolean untuk checkbox. Items dan Default berupa pilihan tunggal untuk radio. |
| CreateStatus, CreateAlert | Title, Text untuk status, Description untuk alert, Type dan Color. Alias CreateStatusIndicator dan CreateInlineAlert. |
| CreateDataTable, CreateTimeline | Columns dan Rows untuk tabel. Items berisi Title, Description dan Time untuk timeline. |
| CreateSparkline | Title dan Values berupa daftar angka. Alias CreateSparklineChart. |
| CreateAccordion | Title, Expanded, Content berupa teks atau daftar. |
| CreateSpinner, CreateEmptyState | Title, Description. Alias CreateLoadingSpinner untuk spinner. |
| CreateCopyButton | Title dan Text. Jika clipboard tidak tersedia, teks dapat disalin manual. |
| CreateBadge | Title, Text, Color |
| CreateProgress | Title, Min, Max, Value, Color, Suffix |
| CreateSegmented | Title, Items, Default, Callback |
| CreateDropdown | Title, Items berupa daftar string atau opsi berkelompok, Default string, Callback |
| CreateMultiDropdown | Title, Items, Default daftar string, Callback |
| CreateTextbox | Title, Placeholder, Default, Callback ketika fokus berpindah |
| CreateKeybind | Title, Default Enum.KeyCode atau kombinasi string, Callback saat diganti, OnPressed untuk keyboard |
| CreateColorPicker | Title, Colors berupa daftar Color3, Default Color3, Callback saat Apply |
| CreateButton | Title, Callback tanpa argumen |
| CreateLabel | Title, teks biasa |
| CreateParagraph | Title, teks tebal yang membungkus |
| CreateDivider | Tanpa opsi |
| CreateImage | Image berupa ID gambar Roblox, Height dalam piksel |

- Kontrol nilai mendukung `Get()`, `Set(value)`, `Set(value, true)` untuk melewati callback, dan `SetVisible(boolean)`. Tambahkan Description untuk keterangan pada kontrol nilai.
- `window:SetAccent(Color3)`, `window:SetGemSize("Small" | "Medium" | "Large")`, `window:Minimize()`, `window:Restore()`, `window:Destroy()`.
- `page:Select()`, `tab:Select()`, `section:SetCollapsed(boolean)`. Section menerima Collapsed dan Column opsional. Urutan otomatis bergantian kiri dan kanan.
- Nama ikon bawaan tersedia melalui `UI.GetIcons()`.
- Banner opsional hanya digunakan di halaman Dashboard pada demo. Berikan Banner = { Title = "...", Subtitle = "...", Image = "rbxassetid://..." } pada CreatePage.
- Logo bawaan adalah gambar V geometris dari elemen Roblox. Untuk logo asli, impor PNG transparan milikmu sebagai gambar Roblox milik proyek dan isi opsi Logo pada CreateWindow dengan ID gambar yang bisa diakses experience. Gunakan format `rbxassetid://123456789` dengan nomor milikmu. Tidak perlu mengunggah gambar untuk mencoba demo.
- Panel menggunakan ukuran area aman ScreenGui. Saat ruang isi kurang dari 452 px, section disusun satu kolom. Saat lebar jendela kurang dari 600 px, sidebar berubah menjadi baris navigasi horizontal yang bisa digulir. Area section bergulir terpisah. Header dan tab tetap terlihat.
- Library dapat berjalan tanpa permintaan HTTP setelah dimuat. Sediakan tombol alternatif untuk aksi keyboard di perangkat sentuh.

## Source modular, Rojo dan pengujian

Edit modul di [src](src/). Urutan penggabungan ditentukan [bundle.luau](bundle.luau). Modul berbagi lingkup lokal saat digabungkan. Jangan mengubah `VeltaraUI.luau` atau isi `dist` secara langsung karena build akan menimpanya. Kedua jalur build menggabungkan ulang source secara otomatis.

[default.project.json](default.project.json) memetakan library ke ReplicatedStorage dan demo ke StarterPlayerScripts. Jalankan `lune run build` lalu `rojo serve default.project.json` dan hubungkan plugin Rojo di Studio. Jalankan ulang build setelah mengubah modul. Script server DataStore tetap opsional dan dipasang terpisah.

Jalankan `lune run build-web` untuk membuat dua file Lua mandiri dan loader. Jika repo berpindah, jalankan `lune run build-web OWNER/REPO main`. Jalankan `lune run tests/Web` untuk memeriksa loader dengan respons HTTP simulasi lokal.

Bila ingin membuat ulang paket dari source, tutup demo lalu jalankan `lune run build` di folder ini dengan Lune 0.11.2. Build menulis ulang model library, demo, backend dan place dan memeriksa source setelah deserialisasi.

Untuk mengulang smoke test, masukkan `tests/Smoke.luau` sebagai ModuleScript bernama Smoke di ReplicatedStorage. Saat Play, jalankan dari Command Bar client.

```luau
local r = game:GetService("ReplicatedStorage")
print(require(r.Smoke)(require(r.VeltaraUI)))
```

Ulangi pola yang sama untuk `Motion`, `Features`, `Persistence`, `Upgrade`, `Refinement`, `Churn` dan `Release`. Tes Upgrade mencakup kontrol baru, profil dan pemulihan dengan backend simulasi. Tes Smoke memakai enam ukuran root UI, memeriksa posisi kolom, batas horizontal, tinggi kanvas, perpindahan tab, kontrol, collapse, minimize, dan restore. Uji perangkat fisik tetap berguna untuk menilai kenyamanan sentuhan.
