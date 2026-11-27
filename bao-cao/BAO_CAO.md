# Báo cáo kiểm tra 3 bản Yu-Gi-Oh! "Legend Reborn"

Ngày kiểm tra: 27/11/2026. Chỉ phân tích tĩnh: giải nén vào thư mục riêng, **không chạy file .exe nào**. Không mở file âm thanh hay hình ảnh (chỉ đọc vài byte header và tính hash để so sánh).

## 1. Ba bản này là gì?

Cả 3 đều là **Yu-Gi-Oh! Power of Chaos – LEGEND REBORN**, một bản mod do fan **RistaR87** làm. Game gốc là **Yu-Gi-Oh! Power of Chaos: Joey the Passion** (Konami, 2004). Bằng chứng:
- File exe được build bằng VC6 ngày 21/05/2004. Trong exe có chuỗi `Joey_01..44.wav`, có thư mục `Audio/joey`, và có khóa registry `SOFTWARE\KONAMI\Yu-Gi-Oh! Power Of Chaos`.
- Tiêu đề cửa sổ trong exe đã bị sửa thành `Yu-Gi-Oh! Yugi Chaos Reborn` (lấy từ bản mod "Chaos Reborn" của sAsUk3, có ghi công trên blog của RistaR87).

| File trên repo | Nội dung thật | Phiên bản |
|---|---|---|
| `Yu_Gi_Oh_The_Legend_Reborn_Win_Setup_EN.zip` (bản đóng gói của oldgamesdownload, 2019) | `Game Files/setup.exe` là WinRAR SFX, bên trong là thư mục `Yu-Gi-Oh! Power of Chaos LEGEND REBORN` | **v1** (phát hành 11/2011, file sửa đến 07/2012). Script SFX ghi: *"1109 cards in total (over 350 are added by me)"* |
| `Y_LEGEND_REBORN_v2.zip` | `YG0 LEGEND REBORN Setup v2.exe` là WinRAR SFX, bên trong là `... LEGEND REBORN v2` | **v2** (14/10/2013). Script ghi: *"1109 cards… (over 400 are added by me)… cards look as the ones in English Anime (DUB)"* |
| `Mege.zip` | **Không phải bản game.** Chỉ có thư mục dữ liệu `Mege\` (6.820 file, không có exe, không có unlocker) | Database bài giống hệt v2. Toàn bộ ảnh bài (`card`, `mini`) và phần lớn file giao diện `y\` được **làm lại trong khoảng 04–10/2026**. Có thêm `card_old`, `mini_old`, `Photoshop` (.psd) và `cursor_before_hd.zip`, nên có vẻ đây là gói thay ảnh bài/giao diện ("HD") dùng đè lên v2. |

Hai installer **không tự chạy lệnh nào**. Script SFX chỉ có `Title=` và `Text=`, không có `Setup=`/`Silent=`, nên installer chỉ giải nén.

## 2. Số lá bài ("full cards")

Database bài nằm trong `Mege\bin#\`: `card_nameeng.bin` gồm 64 byte cho mỗi lá, `card_prop.bin` gồm 4 byte cho mỗi lá. Game đọc thư mục `Mege\` rời: trong exe có đường dẫn cứng `Mege/y/`, `Mege/cursor/…`. Thư mục này ghi đè lên `Mege.dat` (archive KCEJ của Konami, 4.032 file, tên file mã hóa bằng cách đảo nibble). `Mege.dat` chứa bản database cũ hơn từ 12/2010.

| | v1 (EN setup) | v2 | Mege.zip |
|---|---|---|---|
| Số slot trong database | 1114 | 1114 | 1114 (giống v2) |
| Trong đó token | 4 (Insect Monster, Kuriboh, Sheep, Slime) | 4 | 4 |
| **Lá bài chơi được** | **1110** | **1110** | **1110** |
| Tên khác nhau | 1103 (7 lá có 2 artwork) | 1103 | 1103 |
| ID ảnh bài khác nhau (`NNNN_1.bmp`) | 1103 (+11 ảnh art phụ `_2/_3`) | 1103 (+11) | 1103 (+12) |
| Ảnh bài bị thiếu so với danh sách | 0 | 0 | 0 |
| Có bộ mở khóa (`All Cards - UNLOCKER`) | Có | Có | **Không** |

- **So với số chính thức:** theo tác giả, bản mod có **1109 lá**. Con số đo được (1110 lá không tính token) khớp với số đó. Game gốc Joey the Passion có khoảng **771 lá** (theo Giant Bomb và NextQuest). Như vậy bản mod thêm khoảng 340 lá và thay một số lá yếu.
- **v1 và v2 khác nhau ở 32 lá:** v2 thay các lá cũ bằng Dragon Rulers, Fire Fist, Evilswarm, Prophecy… Ví dụ: Dimensional Warrior thành D.D. Warrior Lady, The Rock Spirit thành Redox, Dragon Ruler of Boulders, Key Mace thành Fire Fist – Caribou. Điều này khớp với câu "over 350" (v1) và "over 400" (v2).
- **Kết luận về "full cards":** database của cả 3 bản đã đủ toàn bộ bài của mod và không bản nào thiếu bài. Tuy vậy, **bài chưa được mở sẵn trong bộ sưu tập (trunk)**. Việc mở khóa nằm trong file save `system.dat`. v1 và v2 có kèm `system.dat` "all cards" của RistaR87 (5.062 byte, 05/11/2011). Tôi không giải mã được định dạng save (dữ liệu bị mã hóa), nên điều "save này mở toàn bộ bài" chỉ dựa trên lời tác giả.
- Không bản nào bị mod thêm bài ngoài bản RistaR87. Riêng Mege.zip chỉ thay hình, không thay danh sách bài. File `list_card.txt` của nó có ghi vài tên khác (Battle Steer, Miracle Synchro Fusion…), nhưng `card_nameeng.bin` vẫn giống v2.

## 3. Bảo mật (phân tích tĩnh)

SHA-256 đầy đủ nằm trong [`sha256.txt`](sha256.txt). Không file nào có **chữ ký số (Authenticode)**.

| File | Loại | Đóng gói/nén | Nhận xét |
|---|---|---|---|
| `Yugi Reborn - Normal.exe` (2.076.672 B, `2316…edab`) | Exe game Konami (VC6, 2004) đã bị **sửa chuỗi** bởi người làm mod | Không nén (4 section chuẩn, entropy .text 6.57) | Import bình thường (DirectX/GDI/WinMM/ACM). Ghi registry `HKLM\SOFTWARE\KONAMI\Yu-Gi-Oh! Power Of Chaos` (CommonDir, flcrc). **Không có** API kiểm tra đĩa CD, không có section SafeDisc/SecuROM. Không có URL, IP, winsock hay API inject. |
| `Exporter.exe` (`65df…adbe`) | Công cụ gốc của Konami "2P-DUEL DATA Exporter", build cùng ngày với game | Không nén | Tạo hồ sơ người chơi để đấu 2 người, chỉ đọc/ghi `system.dat`, `deck.ydc`, `Region.dat`. |
| `All Cards - UNLOCKER\AllCards.exe` (`dbd9…57bf`) | **Công cụ hack save:** "Street-Boy All Cards Unlocker" (Y4A, 2008) | **Nén UPX** (UPX1 entropy 7.97), bên trong là **7-Zip SFX** | Xem chi tiết bên dưới. Đây gần như chắc chắn là file làm VirusTotal báo **GameHack/GameTool/HKTL/MulDrop**. |
| `Mege\bin#\HxD Setup\HxDSetupEN.zip` → `setup.exe` | Bộ cài **HxD Hex Editor** (Maël Hörz, 2009, Inno Setup) | Inno Setup | Phần mềm hợp pháp mà người làm mod dùng để sửa file .bin. Không cần để chơi, không nên cài từ đây. Nếu cần thì tải ở trang chính thức mh-nexus.de. |
| 2 installer SFX (`8fca…`, `0328…`) | WinRAR SFX (stub giống hệt nhau, 2011) | RAR | Script chỉ hiện chữ, không tự chạy lệnh. |
| `Yugi Reborn - Fast.exe.lnk` | Shortcut | – | Trỏ tới `D:\Igre\…\Yugi Reborn - Normal.exe -speedy -full`, tức là đường dẫn trên máy tác giả. Shortcut vô hại nhưng có thể phải tạo lại. |

**Đã quét toàn bộ ~15.000 file theo magic byte:** ngoài 3 exe kể trên không có exe nào ẩn dưới đuôi khác. Mọi file .bmp/.wav/.png có header hợp lệ. Mege.zip **không có file thực thi nào**.

**Tìm chuỗi đáng ngờ** (URL, IP, `CurrentVersion\Run`, URLDownloadToFile, WinInet, PowerShell, certutil, CreateRemoteThread, stratum, xmrig, monero…): **không thấy gì**. Chỉ có chuỗi manifest `schemas.microsoft.com` và số phiên bản `6.0.0.0` (bình thường).

### AllCards.exe làm gì (đã giải nén và đọc script)
1. Tự giải nén vào `%TEMP%` 3 file: `Run.cmd`, `Unlocker.inf`, `SYSTEM.DA_` (file cab chứa `system.dat`). Sau đó **chạy ẩn** `Run.cmd`, tức `rundll32 advpack.dll,LaunchINFSection Unlocker.inf,install`. Kiểu "giải nén rồi chạy ẩn" này chính là hành vi dropper mà DrWeb gọi là `Trojan.MulDrop`.
2. Hiện hộp thoại Yes/No: *"Do you want to install all cards on your computer?"*
3. Chép `system.dat` vào `C:\Program Files (x86)\Yu-Gi-Oh! Power Chaos common\`, và chép `Unlocker.inf` vào thư mục hệ thống.
4. Ghi registry `HKLM\SOFTWARE\KONAMI\Yu-Gi-Oh! Power Of Chaos\system`: `CommonDir` (đường dẫn trên) và `flcrc` (mã kiểm tra save). Thêm một mục gỡ cài đặt "(Street-Boy) All Cards Unlocker" trong Uninstall.
5. Tạo shortcut "Common" trên Desktop.

Nó **không** tạo khóa khởi động (Run), không kết nối mạng, không tải thêm gì, không đào coin.

**Kết luận:**
- Không có file crack/no-CD riêng. Exe game đã bị sửa (đổi tên, đổi chuỗi, đọc thư mục `Mege\` rời) và không có kiểm tra đĩa.
- File bị AV gắn nhãn "game hack tool" là **AllCards.exe**. Nó đúng là một PUA/hack tool nhưng tôi không tìm thấy payload độc hại.
- Phân tích tĩnh không chứng minh được 100% là an toàn. Hãy tra các hash trong `sha256.txt` trên VirusTotal để biết chính xác hãng nào báo file nào.

## 4. Nên chơi bản nào và cách chơi

**Khuyên dùng v2** vì đây là bản mới nhất của RistaR87 và có nhiều bài mới hơn. v1 và v2 đều "full" như nhau về database.

1. **Cài đặt:** mở `YG0 LEGEND REBORN Setup v2.exe` bằng 7-Zip hoặc WinRAR như một archive, rồi giải nén vào một thư mục **ngoài Program Files**, ví dụ `D:\Games\`. Không cần chạy installer.
2. Cài **DirectX 9.0c (June 2010 redist)** nếu game báo `Please Install DirectX9`.
3. *(Tùy chọn)* Để dùng ảnh bài mới của Mege.zip: sao lưu thư mục `Mege\` của v2, rồi chép đè thư mục `Mege\` từ Mege.zip. Database giống hệt nhau nên chỉ đổi hình.
4. Chạy `Yugi Reborn - Normal.exe`. Lần đầu nên dùng *Run as administrator* vì game ghi vào HKLM. Có thể tạo shortcut với tham số `-speedy -full` (hoạt ảnh nhanh, toàn màn hình) hoặc `-nosound`.
5. **Mở full bài.** Chọn một trong hai cách:
   - **Cách A (theo tác giả):** chạy `All Cards - UNLOCKER\AllCards.exe` bằng quyền Admin và chọn Yes. Một shortcut "Common" sẽ hiện trên Desktop. Chép `system.dat` trong thư mục `All Cards - UNLOCKER` vào thư mục Common đó, chọn ghi đè.
   - **Cách B (không cần chạy AllCards.exe):** tự làm đúng những gì nó làm. Cách này **chưa được chạy thử**; nếu không được thì quay lại cách A.
     1. Tạo thư mục, ví dụ `D:\Games\YGO_Common`, rồi chép `system.dat` của RistaR87 vào đó.
     2. Tạo file `.reg` với nội dung dưới đây (Windows 64-bit) và nhấp đúp để nhập:
        ```
        Windows Registry Editor Version 5.00

        [HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\KONAMI\Yu-Gi-Oh! Power Of Chaos\system]
        "CommonDir"="D:\\Games\\YGO_Common"
        "flcrc"=hex:82,f5,89,43,01,f8,ed,02,20,84,a0,10,72
        ```
        Windows 32-bit thì bỏ `WOW6432Node\`.
     3. Chạy game bằng quyền Admin.
   - Luôn **sao lưu `system.dat` cũ** trước khi ghi đè.
6. **Bộ bài mẫu:** chép các file `.ydc` trong `Here are some Decks` (v2 có 40 deck, v1 có 35) vào thư mục Common. Sau đó vào **DECK CONSTRUCTION → IMPORT** để nạp.
7. **Lối chơi:** vào *Deck Construction* để xây deck 40–60 lá từ trunk, chọn *Duel* để đấu với máy, có *Tutorial* cho người mới. Nếu chưa mở khóa thì bạn nhận thêm bài sau mỗi trận thắng. Muốn đấu 2 người qua LAN thì dùng `Exporter.exe` để tạo hồ sơ.
8. **Lỗi thường gặp trên Windows 10/11:** nếu mở khóa "không ăn", thường là do game nằm trong Program Files và Windows chuyển hướng file/registry sang VirtualStore (`%LOCALAPPDATA%\VirtualStore`, `HKCU\Software\Classes\VirtualStore`). Cách sửa là để game ngoài Program Files và chạy bằng Admin. Người dùng còn báo AllCards.exe "chỉ dành cho XP", không chạy được trên Windows 8, khi đó dùng cách B. Nếu bị màn hình đen thì thử Compatibility mode Windows XP SP3 hoặc tắt *fullscreen optimizations*.

## 5. Nguồn tham khảo (cùng phiên bản, cùng số bài)
- Blog chính thức của tác giả: http://ristar87mods.blogspot.com/ có bài v2 ngày 14/10/2013 ("1109 cards… over 400 added", thêm Dragon Rulers, Fire Fist, Evilswarm). Tác giả còn làm các mod khác cùng nền PoC như *GX Power of Chaos* (12/2012, cũng 1109 bài), *Zexal*, *5D's*, *Kaiba Corp Ultimate Masters*, *Joey's World*, *Duel of Friendship*, *Arc-V*.
- Bản v1 trên blog mirror (11/2011): http://toakroot.blogspot.com/2011/11/yu-gi-oh-legend-reborn-power-of-chaos.html, cùng hướng dẫn tắt UAC hoặc chạy AllCards.exe bằng quyền Admin, và thêm `-speedy -full` vào shortcut.
- Phần bình luận dưới bài GX mod (cùng unlocker): cách làm là chạy unlocker bằng Admin, chép `system.dat`, rồi lần nào cũng chạy game bằng Admin. Một số người báo lỗi trên Windows 8.
- Số bài gốc của Joey the Passion: https://www.giantbomb.com/games/3030-3483/ (771 lá).
- Cảnh báo: rất nhiều trang SEO rác (edx.ipeindia.org, *.netlify.app, unbrick.id…) mời tải "All Cards Unlocker". **Đừng tải exe từ những trang đó.** File `system.dat` có sẵn trong v1/v2 đã đủ.
