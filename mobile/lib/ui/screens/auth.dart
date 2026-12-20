import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

final Map<String, ScreenSpec> authScreens = {
  'Splash': ScreenSpec(
    'Dapur Kos',
    lead: 'Masak dari yang kamu punya.',
    blocks: [
      (c) => textBlock('Bahan di dapur, rencana di depan mata.', align: TextAlign.center),
      (c) => buttonBlock('Mulai', 'Masuk', action: () {
            AppScope.of(c).login();
            Navigator.of(c).pushNamed('Masuk');
          }),
      (c) => linkBlock('Sudah punya akun? Masuk', 'Masuk'),
    ],
  ),
  'Masuk': ScreenSpec(
    'Selamat datang',
    highlight: 'kembali.',
    back: 'Splash',
    blocks: [
      (c) => fieldBlock('Email', AppScope.of(c).profile.email),
      (c) => fieldBlock('Kata sandi', '••••••••'),
      (c) => linkBlock('Lupa kata sandi?', 'Lupa kata sandi'),
      (c) => buttonBlock('Masuk', 'Stok'),
      (c) => buttonBlock('Daftar', 'Daftar', primary: false),
      (c) => linkBlock('Belum punya akun? Daftar sekarang', 'Daftar'),
    ],
  ),
  'Daftar': ScreenSpec(
    'Mulai dari',
    highlight: 'dapurmu.',
    back: 'Masuk',
    blocks: [
      (c) => fieldBlock('Email', 'nadia@kos.id'),
      (c) => fieldBlock('Kata sandi', '••••••••'),
      (c) => textBlock('Minimal 8 karakter', size: 11.5),
      (c) => fieldBlock('Konfirmasi kata sandi', '••••••••'),
      (c) => textBlock('✓ Setuju untuk menyimpan data stok saya', size: 12.5),
      (c) => buttonBlock('Buat akun', 'Dapur masih kosong'),
      (c) => linkBlock('Sudah punya akun? Masuk', 'Masuk'),
    ],
  ),
  'Masuk — email belum terdaftar': ScreenSpec(
    'Selamat datang',
    highlight: 'kembali.',
    back: 'Masuk',
    blocks: [
      (c) => fieldBlock('Email', 'nadia@kos.id'),
      (c) => textBlock('Email ini belum terdaftar.', color: cDanger, size: 12.5),
      (c) => fieldBlock('Kata sandi', '••••••••'),
      (c) => bannerBlock('Coba daftar dengan email ini, atau periksa lagi ejaannya.', danger: true),
      (c) => buttonBlock('Daftar sekarang', 'Daftar'),
      (c) => buttonBlock('Coba lagi', 'Masuk', primary: false),
    ],
  ),
  'Daftar — email sudah dipakai': ScreenSpec(
    'Mulai dari',
    highlight: 'dapurmu.',
    back: 'Daftar',
    blocks: [
      (c) => fieldBlock('Email', 'nadia@kos.id'),
      (c) => textBlock('Email ini sudah terdaftar.', color: cDanger, size: 12.5),
      (c) => fieldBlock('Kata sandi', '••••••••'),
      (c) => fieldBlock('Konfirmasi kata sandi', '••••••••'),
      (c) => bannerBlock('Masuk untuk melihat stok dan rencana kamu.', danger: true),
      (c) => buttonBlock('Masuk saja', 'Masuk'),
      (c) => buttonBlock('Ganti email', 'Daftar', primary: false),
    ],
  ),
  'Lupa kata sandi': ScreenSpec(
    'Reset',
    highlight: 'kata sandi.',
    back: 'Masuk',
    blocks: [
      (c) => fieldBlock('Email', AppScope.of(c).profile.email),
      (c) => textBlock('Kami kirim tautan ke email ini.'),
      (c) => buttonBlock('Kirim tautan', 'Tautan terkirim'),
      (c) => linkBlock('Kembali ke masuk', 'Masuk'),
    ],
  ),
  'Tautan terkirim': ScreenSpec(
    'Tautan terkirim',
    back: 'Masuk',
    blocks: [(c) => bannerBlock('Tautan reset dikirim ke emailmu.')],
  ),
  'Dapur masih kosong': ScreenSpec(
    'Dapur masih',
    highlight: 'kosong.',
    blocks: [
      (c) => textBlock('Tambahkan beberapa bahan. Setelah itu kami carikan resep yang bisa langsung dimasak.'),
      (c) => buttonBlock('Tambah bahan pertama', 'Tambah bahan'),
      (c) => linkBlock('Nanti saja', 'Stok kosong'),
    ],
  ),
};
