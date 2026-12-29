import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:convena/models/certificate.dart';
import 'package:convena/services/certificate_service.dart';
import 'package:convena/theme.dart';

class VerificateCertificationPage extends StatefulWidget {
  final String? initialCode;

  const VerificateCertificationPage({super.key, this.initialCode});

  @override
  State<VerificateCertificationPage> createState() =>
      _VerificateCertificationPageState();
}

class _VerificateCertificationPageState
    extends State<VerificateCertificationPage> {
  final CertificateService _certificateService = CertificateService();
  final TextEditingController _certController = TextEditingController();

  Certificate? _verifiedCert;
  List<Certificate> _myCertificates = [];
  bool _isLoading = false;
  bool _isLoadingMine = true;
  bool _hasSearched = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.initialCode != null && widget.initialCode!.trim().isNotEmpty) {
      _certController.text = widget.initialCode!.trim();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _verifyCertificate();
      });
    }
    _loadMyCertificates();
  }

  @override
  void dispose() {
    _certController.dispose();
    super.dispose();
  }

  Future<void> _loadMyCertificates() async {
    final list = await _certificateService.fetchMyCertificates();
    if (!mounted) return;
    setState(() {
      _myCertificates = list;
      _isLoadingMine = false;
      if (_certController.text.isEmpty && list.isNotEmpty) {
        _certController.text = list.first.certificateNumber;
      }
    });
  }

  Future<void> _verifyCertificate([String? overrideCode]) async {
    final input = (overrideCode ?? _certController.text).trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Masukkan nomor sertifikat terlebih dahulu',
            style: GoogleFonts.montserrat(),
          ),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    if (overrideCode != null) {
      _certController.text = input;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _hasSearched = false;
      _errorMessage = null;
      _verifiedCert = null;
    });

    try {
      final result = await _certificateService.verifyCertificate(input);
      if (!mounted) return;
      setState(() {
        _verifiedCert = result;
        _hasSearched = true;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('CertificateException: ', '');
        _hasSearched = true;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.grey3,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              'Verifikasi Sertifikat',
              style: GoogleFonts.montserrat(
                color: AppColors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // JUDUL DAN DESKRIPSI
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Column(
                children: [
                  Text(
                    'Verifikasi Keaslian\nE-Sertifikat',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      color: AppColors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Validasi keabsahan dokumen penghargaan, '
                    'kepanitiaan, atau kehadiran peserta acara '
                    'mahasiswa melalui basis data Convena.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      color: AppColors.grey,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),

            // SERTIFIKAT MILIK AKUN YANG SEDANG LOGIN
            if (!_isLoadingMine && _myCertificates.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'SERTIFIKAT SAYA (${_myCertificates.length})',
                  style: GoogleFonts.montserrat(
                    color: AppColors.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ..._myCertificates.map(
                (cert) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: _exampleCertificate(
                    label: '${cert.certificateNumber} • ${cert.eventTitle}',
                    subtitle: cert.displayRoleLabel,
                    code: cert.certificateNumber,
                    dotColor: AppColors.accent,
                    verifyImmediately: true,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // FORM VERIFIKASI
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.grey3,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.grey2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NOMOR SERTIFIKAT / ID',
                    style: GoogleFonts.montserrat(
                      color: AppColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // INPUT NOMOR SERTIFIKAT
                  TextField(
                    controller: _certController,
                    textCapitalization: TextCapitalization.characters,
                    onSubmitted: (_) => _verifyCertificate(),
                    style: GoogleFonts.montserrat(
                      color: AppColors.white,
                      fontSize: 12,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Contoh: CNV-2026-ITB-8821',
                      hintStyle: GoogleFonts.montserrat(
                        color: AppColors.grey,
                        fontSize: 12,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.grey,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: AppColors.black,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // BUTTON VERIFIKASI
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : () => _verifyCertificate(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.black,
                        disabledBackgroundColor: AppColors.grey2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isLoading) ...[
                            const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.black,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ] else ...[
                            const Icon(Icons.check_circle, size: 14),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            _isLoading
                                ? 'MEMVALIDASI...'
                                : 'VERIFIKASI SEKARANG',
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // HASIL VERIFIKASI
            if (_hasSearched)
              _verifiedCert != null
                  ? _verifiedCertificate(_verifiedCert!)
                  : _notFoundCard(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _exampleCertificate({
    required String label,
    required String code,
    required Color dotColor,
    String? subtitle,
    bool verifyImmediately = false,
  }) {
    return GestureDetector(
      onTap: () {
        if (verifyImmediately) {
          _verifyCertificate(code);
        } else {
          setState(() {
            _certController.text = code;
            _hasSearched = false;
            _verifiedCert = null;
            _errorMessage = null;
          });
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.grey3,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: verifyImmediately
                ? AppColors.accent.withValues(alpha: 0.5)
                : AppColors.grey2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.montserrat(
                      color: AppColors.white,
                      fontSize: 11,
                      fontWeight: verifyImmediately
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.montserrat(
                        color: AppColors.grey,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (verifyImmediately)
              const Icon(
                Icons.chevron_right,
                color: AppColors.accent,
                size: 18,
              ),
          ],
        ),
      ),
    );
  }

  Widget _notFoundCard() {
    final isConnectionError = _errorMessage != null;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.grey3,
        border: Border.all(color: AppColors.danger, width: 1.2),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(Icons.cancel_outlined, color: AppColors.danger, size: 40),
          const SizedBox(height: 10),
          Text(
            isConnectionError
                ? 'Gagal Menghubungi Server'
                : 'Sertifikat Tidak Ditemukan',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isConnectionError
                ? _errorMessage!
                : 'Nomor sertifikat "${_certController.text.trim().toUpperCase()}" tidak terdaftar dalam basis data Convena.',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              color: AppColors.grey,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // CARD SERTIFIKAT TERVERIFIKASI (DATA LIVE DARI DATABASE)
  Widget _verifiedCertificate(Certificate cert) {
    final orgLine = cert.company.isNotEmpty
        ? '${cert.organizationName.toUpperCase()} • ${cert.company.toUpperCase()}'
        : cert.organizationName.toUpperCase();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.grey3,
        border: Border.all(color: AppColors.accent, width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // STATUS VERIFIED
          Container(
            color: AppColors.accent,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.black,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cert.verified
                            ? 'SERTIFIKAT RESMI TERVERIFIKASI'
                            : 'STATUS: BELUM TERVERIFIKASI',
                        style: GoogleFonts.montserrat(
                          color: AppColors.black,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.grey2,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    cert.certificateNumber,
                    style: GoogleFonts.montserrat(
                      color: AppColors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ISI SERTIFIKAT
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  orgLine,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    color: AppColors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  cert.displayTitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  cert.displaySubtitle,
                  style: GoogleFonts.montserrat(
                    color: AppColors.grey,
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 10),

                // NAMA PENERIMA
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    cert.recipientName,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      color: AppColors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                if (cert.rank != null && cert.rank!.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B2108),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFF59E0B)),
                    ),
                    child: Text(
                      cert.rank!,
                      style: GoogleFonts.montserrat(
                        color: const Color(0xFFFDE68A),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],

                if (cert.studentId != null &&
                    cert.studentId!.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'NIM: ${cert.studentId}',
                    style: GoogleFonts.montserrat(
                      color: AppColors.white,
                      fontSize: 11,
                    ),
                  ),
                ],

                if (cert.groupMembers.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Anggota: ${cert.groupMembers.join(', ')}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      color: AppColors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // DESKRIPSI KEGIATAN
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.grey2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: GoogleFonts.montserrat(
                        color: AppColors.grey,
                        fontSize: 11,
                        height: 1.6,
                      ),
                      children: [
                        const TextSpan(
                          text: 'Atas partisipasi aktifnya sebagai ',
                        ),
                        TextSpan(
                          text: cert.displayRoleLabel,
                          style: GoogleFonts.montserrat(
                            color: AppColors.accent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const TextSpan(text: ' dalam kegiatan '),
                        TextSpan(
                          text: cert.eventTitle,
                          style: GoogleFonts.montserrat(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text:
                              ' yang diterbitkan pada tanggal ${cert.issueDate}.',
                        ),
                      ],
                    ),
                  ),
                ),

                // TANDA TANGAN DIGITAL (DINAMIS DARI DATABASE)
                if (cert.signatories.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  ...cert.signatories.map(
                    (sig) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _digitalSignature(
                        sig.name,
                        sig.title,
                        sig.idNumber,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 4),

                // QR VERIFICATION
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.grey2,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.qr_code_2,
                        color: AppColors.accent,
                        size: 50,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Otentikasi Convena',
                              style: GoogleFonts.montserrat(
                                color: AppColors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Terdaftar resmi atas email ${cert.recipientEmail}',
                              style: GoogleFonts.montserrat(
                                color: AppColors.grey,
                                fontSize: 10,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _digitalSignature(String name, String role, String? idNumber) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.grey2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.accent),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '[Signed Digitally with Key]',
              style: GoogleFonts.montserrat(
                color: AppColors.accent,
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              color: AppColors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            idNumber != null && idNumber.isNotEmpty
                ? '$role • $idNumber'
                : role,
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(color: AppColors.grey, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
