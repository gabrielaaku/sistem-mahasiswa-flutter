class Mahasiswa {
  final int? id;
  final String nim;
  final String nama;
  final String jurusan;

  Mahasiswa({
    this.id,
    required this.nim,
    required this.nama,
    required this.jurusan,
  });

  factory Mahasiswa.fromJson(Map<String, dynamic> json) {
    return Mahasiswa(
      id: json['id'],
      nim: json['nim'],
      nama: json['nama'],
      jurusan: json['jurusan'],
    );
  }

  Map<String, dynamic> toJson() => {
        'nim': nim,
        'nama': nama,
        'jurusan': jurusan,
      };
}
