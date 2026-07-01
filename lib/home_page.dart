import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Box mahasiswaBox = Hive.box('mahasiswaBox');

  final TextEditingController nimController = TextEditingController();
  final TextEditingController namaController = TextEditingController();

  bool isEdit = false;
  int? selectedIndex;

  // CREATE
  void simpanData() {
    if (nimController.text.isEmpty || namaController.text.isEmpty) {
      return;
    }

    mahasiswaBox.add({'nim': nimController.text, 'nama': namaController.text});

    clearForm();

    setState(() {});
  }

  // UPDATE
  void editData(int index) {
    final data = mahasiswaBox.getAt(index);

    nimController.text = data['nim'];
    namaController.text = data['nama'];

    isEdit = true;
    selectedIndex = index;

    setState(() {});
  }

  void updateData() {
    mahasiswaBox.putAt(selectedIndex!, {
      'nim': nimController.text,
      'nama': namaController.text,
    });

    clearForm();

    setState(() {});
  }

  // DELETE
  void hapusData(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Konfirmasi"),
          content: const Text("Yakin ingin menghapus data?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                mahasiswaBox.deleteAt(index);

                Navigator.pop(context);

                setState(() {});
              },
              child: const Text("Hapus"),
            ),
          ],
        );
      },
    );
  }

  void clearForm() {
    nimController.clear();
    namaController.clear();

    isEdit = false;
    selectedIndex = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CRUD Hive Mahasiswa"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nimController,
              decoration: const InputDecoration(
                labelText: "NIM",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: "Nama",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isEdit ? updateData : simpanData,
                child: Text(isEdit ? "Update" : "Simpan"),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: mahasiswaBox.length,
                itemBuilder: (context, index) {
                  final data = mahasiswaBox.getAt(index);

                  return Card(
                    child: ListTile(
                      title: Text(data['nama']),
                      subtitle: Text(data['nim']),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => editData(index),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => hapusData(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
