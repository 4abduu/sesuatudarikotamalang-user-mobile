import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/feature_tour.dart';
import '../../../shared/app_scaffold.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  bool _creator = false;
  final _search = TextEditingController();
  final _roleKey = GlobalKey();
  final _firstTopicKey = GlobalKey();
  final _tourKey = GlobalKey();
  FeatureTourHandle? _tour;

  @override
  void dispose() {
    _tour?.close();
    _search.dispose();
    super.dispose();
  }

  static const _buyerTopics = <_GuideTopic>[
    _GuideTopic('Memulai aplikasi', 'Akun dan akses dasar',
        'Buat akun agar pesanan, pembayaran, dan ulasan tersimpan.', [
      'Buka Akun lalu pilih Daftar jika belum memiliki akun.',
      'Login memakai email dan password, atau gunakan Google.',
      'Jika lupa password, buka Lupa Password dan ikuti OTP dari email.'
    ]),
    _GuideTopic(
        'Mengenal beranda',
        'Pickup, karya pilihan, dan kreator',
        'Beranda membantu kamu memilih karya dan melihat ketersediaan pickup hari ini.',
        [
          'Baca baris pickup untuk mengetahui slot tersedia, libur, selesai, atau penuh. Ketuk barisnya untuk membuka katalog.',
          'Rentang jam yang tampil adalah slot pickup yang tersedia, bukan jam buka toko. Pilih slot pastinya saat memesan.',
          'Geser deretan Paling banyak diburu dan Kenal para kreator untuk melihat pilihan lainnya; tekan Semua untuk membuka daftar lengkap.',
          'Buka Cerita di balik karya untuk membaca cerita produk pilihan.'
        ]),
    _GuideTopic('Menjelajahi produk', 'Cari dan urutkan karya',
        'Gunakan katalog untuk melihat karya artisan Kayutangan Heritage.', [
      'Buka Katalog dari navigasi bawah.',
      'Pilih kategori atau gunakan pencarian untuk mempersempit hasil.',
      'Pilih urutan Rekomendasi, Terbaru, Termurah, Termahal, atau Terlaris.',
      'Buka kartu produk untuk melihat foto, cerita, kreator, varian, harga, dan stok.'
    ]),
    _GuideTopic('Mengenal kreator', 'Cari karya dari kreator tertentu',
        'Profil kreator menampilkan identitas dan karya mereka.', [
      'Buka kreator dari beranda, daftar kreator, atau detail produk.',
      'Ketik nama karya di kolom Cari karya kreator ini. Hasil diperbarui setelah kamu berhenti mengetik sejenak.',
      'Produk yang stoknya habis tetap terlihat di bagian terakhir daftar karya kreator. Pilih produk atau varian yang tersedia untuk memesan.'
    ]),
    _GuideTopic(
        'Memilih varian',
        'Pastikan pilihan sesuai sebelum memesan',
        'Produk dengan lebih dari satu opsi menampilkan kombinasi seperti S / Hitam.',
        [
          'Pilih satu nilai pada setiap opsi, misalnya ukuran dan warna.',
          'Periksa badge varian pada foto dan ringkasan pilihan.',
          'Jika stok kombinasi habis, pilih kombinasi lain yang masih tersedia.'
        ]),
    _GuideTopic(
        'Keranjang dan pilihan belanja',
        'Pilih barang atau satu kreator sekaligus',
        'Keranjang menyimpan produk dan varian secara terpisah. Menaruh barang di keranjang belum menahan stok.',
        [
          'Tekan Keranjang pada detail produk lalu pilih varian dan jumlah dari panel bawah.',
          'Barang dari kreator yang sama dikelompokkan. Nama kreator tetap terlihat meskipun hanya ada satu barang.',
          'Centang barang tertentu, checkbox di sebelah nama kreator untuk memilih barang kreator itu, atau Pilih semua.',
          'Gunakan tombol tambah atau kurang untuk mengubah jumlah. Ketuk pilihan varian untuk menggantinya.',
          'Geser barang ke kiri untuk menghapusnya. Periksa subtotal barang terpilih sebelum Checkout.'
        ]),
    _GuideTopic('Membuat pesanan', 'Pilih barang, jadwal, dan pembayaran',
        'Pesanan pickup dibuat setelah kamu mengonfirmasi pilihan.', [
      'Mulai pemesanan dari detail produk atau Checkout di keranjang.',
      'Periksa varian dan jumlah, lalu pilih tanggal dan slot pickup yang tersedia.',
      'Pilih Bayar Online (Midtrans) atau Bayar di Toko (Cash/QRIS).',
      'Periksa ringkasan, lalu tekan Pesan Sekarang.'
    ]),
    _GuideTopic(
        'Checkout beberapa produk',
        'Satu jadwal untuk beberapa barang',
        'Barang yang dipilih masuk dalam satu pesanan dengan satu jadwal pickup dan tiket QR.',
        [
          'Pilih beberapa barang di Keranjang lalu tekan Checkout.',
          'Pilih tanggal, slot pickup, dan metode pembayaran.',
          'Ketersediaan semua barang diperiksa kembali saat memesan.',
          'Jika ada barang yang tidak tersedia, ikuti pesan yang tampil lalu perbarui pilihan atau jumlahnya.'
        ]),
    _GuideTopic('Pembayaran Midtrans', 'Bayar online sebelum mengambil',
        'Selesaikan pembayaran sebelum batas waktu pada pesanan berakhir.', [
      'Pilih Bayar Online (Midtrans) dan ikuti petunjuk pada halaman pembayaran.',
      'Jika halaman tertutup, buka Akun > Riwayat Pesanan > detail pesanan, lalu tekan Bayar Sekarang jika masih tersedia.',
      'Gunakan Selesai / Cek Status Pembayaran setelah membayar dan periksa status pesanan.',
      'Jangan membuat pesanan baru hanya karena halaman pembayaran tertutup. Jika sudah membayar tetapi status belum berubah, periksa kembali atau hubungi admin.'
    ]),
    _GuideTopic('Bayar di toko', 'Tunai atau QRIS saat mengambil',
        'Metode Cash/QRIS memungkinkan kamu membayar di toko saat pickup.', [
      'Pilih Bayar di Toko (Cash/QRIS) ketika memesan.',
      'Perhatikan batas waktu penahanan barang pada detail pesanan.',
      'Datang sesuai jadwal, tunjukkan tiket QR, lalu selesaikan pembayaran dengan admin toko.',
      'Jika terkendala datang, hubungi admin sebelum batas waktu habis. Perpanjangan mengikuti keputusan admin.'
    ]),
    _GuideTopic(
        'Status dan batas waktu pesanan',
        'Periksa pembayaran serta pengambilan',
        'Buka Akun > Riwayat Pesanan untuk melihat status dan batas waktu setiap pesanan.',
        [
          'Menunggu Bayar berarti pembayaran belum dikonfirmasi; Lunas berarti pembayaran telah dikonfirmasi; Selesai berarti pengambilan telah diselesaikan.',
          'Periksa barang, varian, jumlah, jadwal, dan batas waktu di detail pesanan.',
          'Jika kedaluwarsa atau dibatalkan, ikuti informasi pada detail pesanan. Jika kamu sudah membayar, hubungi admin untuk pengecekan.',
          'Pesanan lunas yang melewati batas pengambilan tetap dianggap terjual. Hubungi admin jika ada kendala; refund mengikuti ketentuan yang ditampilkan.'
        ]),
    _GuideTopic('Pembatalan dan refund', 'Ajukan sesuai kondisi pesanan',
        'Pengembalian dana diproses manual melalui admin.', [
      'Untuk pesanan belum dibayar, gunakan Batalkan Pembelian Pickup jika tombol tersedia, lalu konfirmasi.',
      'Untuk pesanan lunas, baca ketentuan pada detail pesanan dan gunakan Ajukan pembatalan via WhatsApp jika masih memenuhi batas waktu.',
      'Ikuti batas waktu refund pada pesanan. Permintaan pembeli setelah batas waktu tidak dapat diajukan seperti biasa; jika ada kendala dari toko, hubungi admin.',
      'Pantau status refund di detail pesanan atau gunakan Tanya status refund via WhatsApp. Mengirim pesan belum berarti refund selesai.'
    ]),
    _GuideTopic(
        'Jadwal pickup dan hari libur',
        'Pilih waktu yang masih tersedia',
        'Ketersediaan slot dapat berubah selama kamu memilih barang.', [
      'Pilih tanggal dan slot yang dapat dipesan pada kalender pickup.',
      'Slot penuh, lewat, atau ditutup tidak dapat dipilih. Pilih waktu lain jika slot berubah saat pesanan dikirim.',
      'Tanggal libur tidak menerima pickup. Baca keterangan libur yang tersedia.',
      'Jika pesananmu terdampak libur, baca pemberitahuan pada detail pesanan dan hubungi admin untuk tindak lanjut.'
    ]),
    _GuideTopic('Pickup dan tiket QR', 'Ambil pesanan di toko',
        'Admin memeriksa tiket QR ketika kamu mengambil barang.', [
      'Datang sesuai jadwal dan lokasi pickup yang tercantum.',
      'Buka detail pesanan dan tunjukkan tiket QR kepada admin.',
      'Untuk pembayaran online, pastikan status sudah Lunas. Untuk Cash/QRIS, selesaikan pembayaran di toko.',
      'Jika tiket tidak tersedia atau status bermasalah, hubungi admin melalui informasi pada pesanan.'
    ]),
    _GuideTopic(
        'Memberi dan melihat ulasan',
        'Ulasan per barang setelah pesanan selesai',
        'Ulasan membantu pembeli lain mengenal karya yang sudah kamu beli.', [
      'Buka pesanan berstatus Selesai lalu tekan Beri Ulasan pada barang yang belum diulas.',
      'Isi rating dan komentar, lalu tekan Kirim Ulasan.',
      'Pesanan beberapa barang menyediakan pilihan ulasan untuk masing-masing barang.',
      'Lihat kembali melalui Akun > Ulasan Saya atau tombol Lihat Ulasan pada detail pesanan.'
    ]),
    _GuideTopic(
        'Notifikasi',
        'Lihat informasi terbaru',
        'Notifikasi memberi tahu perubahan pesanan, produk, stok, dan pengajuan.',
        [
          'Buka ikon notifikasi dari navigasi aplikasi.',
          'Badge menunjukkan jumlah notifikasi yang belum dibaca.',
          'Ketuk notifikasi untuk membacanya, atau gunakan opsi hapus sesuai kebutuhan.'
        ]),
    _GuideTopic(
        'Marketplace',
        'Beli melalui toko eksternal',
        'Link Shopee, Tokopedia, dan TikTok Shop dibuka di aplikasi marketplace atau browser eksternal.',
        [
          'Buka detail produk yang memiliki link marketplace.',
          'Tekan Beli di Marketplace lalu pilih platform yang diinginkan.',
          'Pastikan aplikasi marketplace sudah terpasang jika ingin membukanya langsung.'
        ]),
    _GuideTopic('Nama dan foto profil', 'Ubah identitas akun',
        'Buka Akun > Pengaturan Akun untuk mengelola profil.', [
      'Ubah nama lalu tekan Simpan Nama.',
      'Tekan Ganti foto profil, pilih gambar, lalu atur potongannya sebelum menyelesaikan perubahan.',
      'Gunakan Hapus foto profil dan konfirmasi jika ingin kembali ke gambar bawaan.'
    ]),
    _GuideTopic('Email, password, dan keamanan', 'Jaga akses akunmu',
        'Pengaturan Akun menyediakan perubahan email dan password.', [
      'Pada Ganti Email (OTP), isi email baru lalu minta kode. Kode verifikasi dikirim ke email lama.',
      'Masukkan OTP untuk menyelesaikan perubahan email. Pastikan kamu masih bisa membuka email lama.',
      'Pada Ganti Password, isi data yang diminta dan konfirmasi password baru. Gunakan reset melalui email jika lupa password lama.',
      'Jangan bagikan OTP atau password. Keluar dari akun jika memakai perangkat bersama.'
    ]),
    _GuideTopic('Informasi toko dan bantuan', 'Temukan kontak toko',
        'Tentang Kami memuat informasi toko dan cara menghubunginya.', [
      'Buka Akun > Tentang Kami untuk melihat informasi yang tersedia.',
      'Gunakan kontak toko untuk menanyakan karya atau kendala pengambilan.',
      'Untuk masalah pesanan, gunakan tombol WhatsApp pada detail pesanan agar informasi pesanan ikut disertakan.'
    ]),
    _GuideTopic('Pembaruan aplikasi', 'Jaga aplikasi tetap kompatibel',
        'Versi lama dapat dihentikan jika server membutuhkan fitur baru.', [
      'Jika muncul layar Aplikasi perlu diperbarui, gunakan APK terbaru dari developer.',
      'Jika belum tersedia, tekan Hubungi developer atau kirim email ke help.sesuatudarikotamalang@gmail.com.',
      'Jangan menghapus aplikasi sebelum memastikan akun dan akses login masih tersedia.'
    ]),
    _GuideTopic('Menjadi kreator', 'Ajukan brand untuk menitipkan karya',
        'Pengajuan kreator diperiksa sebelum akses dashboard diberikan.', [
      'Buka Akun > Jadi Kreator.',
      'Isi data brand, kontak, deskripsi, dan foto yang diminta.',
      'Pantau Akun > Status Pengajuan Kreator dan baca catatan yang tampil.',
      'Setelah disetujui, buka Dashboard Kreator dari Akun.'
    ]),
  ];

  static const _creatorTopics = <_GuideTopic>[
    _GuideTopic('Memulai sebagai kreator', 'Siapkan profil toko',
        'Profil Toko adalah identitas brand yang dilihat pembeli.', [
      'Buka Akun > Dashboard Kreator > Profil Toko.',
      'Perbarui nama brand, foto, dan bio sesuai informasi tokomu.',
      'Simpan perubahan, lalu periksa tampilan profil publik melalui daftar kreator.',
      'Gunakan Pengaturan Akun untuk mengubah identitas login; profil toko dikelola dari dashboard.'
    ]),
    _GuideTopic('Menambah produk', 'Lengkapi informasi sebelum diajukan',
        'Produk baru menunggu persetujuan admin sebelum tampil di katalog.', [
      'Buka Dashboard Kreator > Produk Saya lalu Tambah Produk.',
      'Isi nama, deskripsi, deskripsi singkat, kategori, dan harga. Unggah minimal satu foto produk.',
      'Aktifkan Limited Edition hanya untuk karya edisi terbatas.',
      'Susun varian dan stok, lalu periksa seluruh informasi sebelum menekan Tambah Produk.',
      'Pantau status persetujuan di Produk Saya.'
    ]),
    _GuideTopic(
        'Foto dan tautan varian',
        'Cocokkan foto dengan pilihan produk',
        'Foto membantu pembeli membedakan motif, warna, atau kombinasi varian.',
        [
          'Isi opsi varian agar pilihan pengaitan foto tersedia.',
          'Tambahkan foto produk lalu kaitkan dengan pilihan varian yang sesuai.',
          'Periksa urutan dan pengaitan foto sebelum menyimpan produk.',
          'Jika unggahan ditolak, baca pesannya dan pilih foto yang sesuai. Simpan perubahan foto sebelum keluar dari formulir.'
        ]),
    _GuideTopic(
        'Varian dan stok',
        'Kelola stok setiap kombinasi',
        'Struktur varian dikunci setelah produk dibuat; stok setiap kombinasi tetap dapat diubah.',
        [
          'Saat menambah produk, buat opsi seperti Ukuran dan Warna dengan nilai S, M, L serta Merah, Hitam.',
          'Kombinasi seperti S / Merah dan M / Hitam dibuat otomatis.',
          'Tekan angka stok pada kombinasi yang ingin diubah, isi jumlah sesuai barang yang tersedia, lalu simpan produk.',
          'Periksa opsi dan nilainya sebelum pertama kali menyimpan karena struktur tidak dapat diedit setelahnya.',
          'Gunakan ikon bantuan atau tur pada bagian varian jika perlu contoh.'
        ]),
    _GuideTopic('Tautan marketplace produk', 'Atur tujuan pembelian eksternal',
        'Pengaturan marketplace tersedia pada formulir produk.', [
      'Buka Tambah Produk atau Edit Produk dan temukan pengaturan marketplace.',
      'Isi tautan produk untuk platform yang digunakan sesuai pilihan pada formulir.',
      'Periksa pesan validasi tautan sebelum menyimpan.',
      'Jika memakai tujuan halaman toko, pembeli akan diberi keterangan bahwa tautannya bukan halaman produk khusus.'
    ]),
    _GuideTopic('Menulis cerita dan foto proses', 'Ceritakan asal-usul karya',
        'Cerita dikelola melalui Cerita Saya, terpisah dari formulir produk.', [
      'Buka Dashboard Kreator > Cerita Saya, lalu pilih Tambah Cerita atau Edit pada karya.',
      'Isi judul dan cerita berdasarkan bahan, inspirasi, atau konteks karya yang sebenarnya.',
      'Tambahkan keterangan proses pembuatan serta foto proses jika tersedia.',
      'Simpan cerita setelah memeriksa tulisan dan fotonya.'
    ]),
    _GuideTopic('Membuat cerita dengan AI', 'Periksa draf sebelum menyimpan',
        'AI membantu menyusun draf dari informasi yang kamu berikan.', [
      'Buka formulir cerita melalui Cerita Saya, lalu tekan Bantu Tulis dengan AI.',
      'Isi Motif / objek yang digambar. Tambahkan proses pembuatan dan inspirasi jika ada.',
      'Tekan Buat Draft, lalu periksa judul, cerita, dan proses yang dihasilkan.',
      'Pilih Gunakan Draft Ini untuk mengisi formulir. Jika sudah ada tulisan, perhatikan konfirmasi penggantiannya.',
      'Perbaiki informasi yang tidak tepat lalu simpan cerita. Memakai draf belum menyimpan cerita.',
      'Jika hasil belum sesuai, gunakan Buat Ulang atau Tulis Sendiri.'
    ]),
    _GuideTopic(
        'Status dan perubahan produk',
        'Baca keputusan serta catatan admin',
        'Produk Saya menampilkan status produk dan penjelasannya.', [
      'Menunggu berarti produk sedang ditinjau dan belum tampil di katalog.',
      'Jika Ditolak, baca alasan admin, perbaiki produk, lalu simpan untuk mengajukan ulang.',
      'Jika Disembunyikan, baca catatan admin dan hubungi admin bila perlu penjelasan.',
      'Stok habis berbeda dari produk Ditarik. Perbarui stok sesuai barang fisik yang tersedia.',
      'Jika Ditarik, produk tidak bisa diaktifkan kembali. Gunakan Ajukan produk baru untuk mengirim produk pengganti jika tombol tersedia.'
    ]),
    _GuideTopic(
        'Penjualan dan pengambilan barang',
        'Koordinasi dengan admin toko',
        'Pengambilan pesanan dan pemeriksaan tiket QR ditangani admin toko.', [
      'Pantau notifikasi penjualan dan stok dari aplikasi.',
      'Hubungi admin untuk koordinasi barang titipan atau kendala pesanan.',
      'Lihat ringkasan penjualan melalui Laporan Saya setelah laporan bulanan diterbitkan.'
    ]),
    _GuideTopic(
        'Laporan dan bagi hasil',
        'Periksa laporan bulanan yang tersedia',
        'Laporan hanya mencakup penjualan melalui aplikasi, tidak termasuk penjualan di kasir.',
        [
          'Buka Dashboard Kreator > Laporan Saya.',
          'Pilih bulan dari laporan yang tersedia. Laporan muncul setelah difinalkan admin.',
          'Baca jumlah barang terjual, nilai penjualan, dan bagian kreator pada laporan.',
          'Persentase bagi hasil mengikuti pengaturan platform. Hubungi admin jika ada data yang perlu diklarifikasi.'
        ]),
    _GuideTopic(
        'Notifikasi dan keamanan akun',
        'Pantau kabar produk serta akses akun',
        'Notifikasi membantu mengikuti penjualan, stok, dan keputusan admin.', [
      'Buka Notifikasi untuk membaca kabar produk atau pengajuan dan hapus pesan yang tidak diperlukan.',
      'Gunakan Akun > Pengaturan Akun untuk mengelola email dan password. Panduan lengkapnya ada pada peran Pengguna.',
      'Jangan bagikan OTP atau password dan keluar jika memakai perangkat bersama.',
      'Hubungi admin jika menemukan perubahan produk atau akun yang tidak kamu lakukan.'
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final topics = (_creator ? _creatorTopics : _buyerTopics)
        .where((topic) => topic.matches(query))
        .toList();
    return AppScaffold(
      title: 'Panduan Penggunaan',
      showBottomNav: false,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Pilih panduan sesuai peranmu', style: AppTextStyles.h2),
          const SizedBox(height: 6),
          Text('Buka topik untuk melihat langkah-langkah penggunaan aplikasi.',
              style: AppTextStyles.bodyMuted),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: _RoleButton(
                    key: _roleKey,
                    label: 'Pengguna',
                    icon: Icons.shopping_bag_outlined,
                    selected: !_creator,
                    onTap: () {
                      _tour?.close();
                      setState(() => _creator = false);
                    })),
            const SizedBox(width: 10),
            Expanded(
                child: _RoleButton(
                    label: 'Kreator',
                    icon: Icons.storefront_outlined,
                    selected: _creator,
                    onTap: () {
                      _tour?.close();
                      setState(() => _creator = true);
                    })),
          ]),
          const SizedBox(height: 10),
          TextField(
            controller: _search,
            onChanged: (_) {
              _tour?.close();
              setState(() {});
            },
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: 'Cari topik panduan',
              hintText: 'Contoh: refund, stok, foto',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: () {
                        _tour?.close();
                        setState(_search.clear);
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: _tourKey,
              onPressed: () {
                FocusScope.of(context).unfocus();
                _tour?.close();
                _tour = showFeatureTour(context, [
                  FeatureTourStep(
                      target: _roleKey,
                      title: 'Pilih peran',
                      description:
                          'Pilih Pengguna atau Kreator agar panduan yang tampil sesuai kebutuhanmu.'),
                  if (topics.isNotEmpty)
                    FeatureTourStep(
                        target: _firstTopicKey,
                        title: 'Buka topik',
                        description:
                            'Tekan salah satu topik untuk melihat langkah penggunaan fitur secara bertahap. Gunakan Cari topik panduan untuk menyaring judul dan isinya.'),
                  FeatureTourStep(
                      target: _tourKey,
                      title: 'Ulangi kapan saja',
                      description:
                          'Tur ini bisa dibuka lagi dari halaman Panduan Penggunaan.'),
                ]);
              },
              icon: const Icon(Icons.tour_outlined),
              label: const Text('Tur halaman panduan'),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.soft),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.lightbulb_outline, color: AppColors.mustard),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(
                      _creator
                          ? 'Tips: periksa struktur varian sebelum menyimpan produk. Setelah itu, struktur dikunci dan stok tetap bisa diubah.'
                          : 'Tips: jika keluar dari Midtrans, buka detail pesanan dan tekan Bayar Sekarang selama tombol masih tersedia.',
                      style: AppTextStyles.body.copyWith(height: 1.45))),
            ]),
          ),
          const SizedBox(height: 14),
          if (topics.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                  'Topik tidak ditemukan untuk peran ini. Coba kata lain, hapus pencarian, atau pilih peran lainnya.',
                  style: AppTextStyles.body),
            ),
          ...topics.asMap().entries.map((entry) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 0,
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppColors.border)),
                key: entry.key == 0 ? _firstTopicKey : null,
                child: ExpansionTile(
                  key: ValueKey('${_creator}_${entry.value.title}'),
                  leading: const Icon(Icons.menu_book_outlined,
                      color: AppColors.primary),
                  title: Text(entry.value.title, style: AppTextStyles.label),
                  subtitle:
                      Text(entry.value.subtitle, style: AppTextStyles.caption),
                  childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  children: [
                    Align(
                        alignment: Alignment.centerLeft,
                        child: Text(entry.value.intro,
                            style: AppTextStyles.body.copyWith(height: 1.4))),
                    const SizedBox(height: 8),
                    for (var i = 0; i < entry.value.steps.length; i++)
                      ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          leading: CircleAvatar(
                              radius: 11,
                              backgroundColor: AppColors.surfaceAlt,
                              child: Text('${i + 1}',
                                  style: AppTextStyles.caption)),
                          title: Text(entry.value.steps[i],
                              style: AppTextStyles.body)),
                  ],
                ),
              )),
        ]),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleButton(
      {super.key,
      required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 48),
        foregroundColor: selected ? AppColors.onPrimary : AppColors.primary,
        backgroundColor: selected ? AppColors.primary : AppColors.surface,
        side:
            BorderSide(color: selected ? AppColors.primary : AppColors.border),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _GuideTopic {
  final String title;
  final String subtitle;
  final String intro;
  final List<String> steps;

  const _GuideTopic(this.title, this.subtitle, this.intro, this.steps);

  bool matches(String query) {
    final content = '$title $subtitle $intro ${steps.join(' ')}'.toLowerCase();
    return query.split(RegExp(r'\s+')).every(content.contains);
  }
}