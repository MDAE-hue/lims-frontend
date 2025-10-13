import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LabTaskDetailScreen extends StatefulWidget {
  final String role;
  const LabTaskDetailScreen({super.key, required this.role});

  @override
  State<LabTaskDetailScreen> createState() => _LabTaskDetailScreenState();
}

class _LabTaskDetailScreenState extends State<LabTaskDetailScreen> {
  final TextEditingController samplingDate = TextEditingController();
  final TextEditingController analysisDate = TextEditingController();

  List<Map<String, String>> rows = [
    {
      "bahan": "",
      "jenis": "",
      "metode": "",
      "standar": "",
      "deskripsi": "",
      "hasil": "",
      "unit": "",
    }
  ];

  void addRow() {
    setState(() {
      rows.add({
        "bahan": "",
        "jenis": "",
        "metode": "",
        "standar": "",
        "deskripsi": "",
        "hasil": "",
        "unit": "",
      });
    });
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.teal,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  Widget _buildTextField(String label, Function(String) onChanged, {TextEditingController? controller, bool readOnly = false, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f6f9),
      appBar: AppBar(
        title: Text(
          "Process Report #027/AR/TEC-LAB/X/2025 - ${widget.role}",
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.teal[600],
        centerTitle: true,
        elevation: 3,
        shadowColor: Colors.black26,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sampling Section
            const Text(
              "🧪 Sampling Section",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
            ),
            const SizedBox(height: 8),
            _buildTextField(
              "Tanggal Sampling",
              (v) {},
              controller: samplingDate,
              readOnly: true,
              onTap: () => _selectDate(context, samplingDate),
            ),

            const SizedBox(height: 20),
            const Text(
              "🔬 Analysis Section",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
            ),
            const SizedBox(height: 8),
            _buildTextField(
              "Tanggal Analisis",
              (v) {},
              controller: analysisDate,
              readOnly: true,
              onTap: () => _selectDate(context, analysisDate),
            ),

            const SizedBox(height: 20),
            const Text(
              "📋 Data Hasil Analisis",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
            ),
            const SizedBox(height: 8),

            // Dynamic Table Inputs
            Column(
              children: [
                for (int i = 0; i < rows.length; i++)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Sample #${i + 1}",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 8),
                          _buildTextField("Bahan", (val) => rows[i]["bahan"] = val),
                          DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: "Jenis",
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            items: const [
                              DropdownMenuItem(value: "padat", child: Text("Padat")),
                              DropdownMenuItem(value: "cair", child: Text("Cair")),
                            ],
                            onChanged: (val) => rows[i]["jenis"] = val ?? "",
                          ),
                          const SizedBox(height: 10),
                          _buildTextField("Metode", (val) => rows[i]["metode"] = val),
                          _buildTextField("Standar", (val) => rows[i]["standar"] = val),
                          _buildTextField("Deskripsi", (val) => rows[i]["deskripsi"] = val),
                          _buildTextField("Hasil", (val) => rows[i]["hasil"] = val),
                          _buildTextField("Unit", (val) => rows[i]["unit"] = val),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: addRow,
                  icon: const Icon(Icons.add, color: Colors.teal),
                  label: const Text("Tambah Baris", style: TextStyle(color: Colors.teal)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.teal),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),
            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text("Kembali"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[500],
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("✅ Data disimpan (dummy)")),
                    );
                  },
                  icon: const Icon(Icons.save),
                  label: const Text("Simpan"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("🚀 Laporan difinalisasi (dummy)")),
                    );
                  },
                  icon: const Icon(Icons.verified),
                  label: const Text("Finalisasi"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple[600],
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
