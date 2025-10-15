import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../helper/api.dart';

class LabTaskDetailScreen extends StatefulWidget {
  final String role;
  final int reportId;
  const LabTaskDetailScreen({super.key, required this.role, required this.reportId});

  @override
  State<LabTaskDetailScreen> createState() => _LabTaskDetailScreenState();
}

class _LabTaskDetailScreenState extends State<LabTaskDetailScreen> {
  final TextEditingController samplingDate = TextEditingController();
  final TextEditingController analysisDate = TextEditingController();

  bool loading = false;
  List<Map<String, dynamic>> rows = [];

  List<LookupItem> methods = [];
  List<LookupItem> standards = [];
  List<LookupItem> units = [];
  List<LookupItem> testTypes = [];

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => loading = true);
    try {
      methods = await LookupApi().getMethods();
      standards = await LookupApi().getStandards();
      units = await LookupApi().getUnits();
      testTypes = await LookupApi().getTestTypes();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("❌ Gagal load lookup: $e")));
    } finally {
      setState(() => loading = false);
    }

    await _fetchReportDetails();
  }

  Future<void> _fetchReportDetails() async {
    try {
      setState(() => loading = true);

      final report = await ReportApi().detail(widget.reportId);
      if (report != null) {
        samplingDate.text = report.raw?['sampling_date'] ?? '';
        analysisDate.text = report.raw?['analysis_date'] ?? '';
      }

      final tests = await TestApi().getByReport(widget.reportId);
      if (tests.isNotEmpty) {
        rows = tests.map((t) {
          return {
            "id": t.id,
            "bahan": t.bahanPengujian ?? '',
            "jenis": testTypes
                    .firstWhere((e) => e.id == t.testTypeId,
                        orElse: () => LookupItem(id: 0, name: ''))
                    .name ??
                '',
            "metode": methods
                    .firstWhere((e) => e.id == t.methodId,
                        orElse: () => LookupItem(id: 0, name: ''))
                    .name ??
                '',
            "standar": standards
                    .firstWhere((e) => e.id == t.standardId,
                        orElse: () => LookupItem(id: 0, name: ''))
                    .name ??
                '',
            "deskripsi": t.description ?? '',
            "hasil": t.result ?? '',
            "unit": units
                    .firstWhere((e) => e.id == t.unitId,
                        orElse: () => LookupItem(id: 0, name: ''))
                    .name ??
                '',
          };
        }).toList();
      }

      if (rows.isEmpty) addRow();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("❌ Gagal load data: $e")));
    } finally {
      setState(() => loading = false);
    }
  }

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

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Widget _buildTextField(String label, Function(String) onChanged,
      {TextEditingController? controller,
      bool readOnly = false,
      VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onChanged: onChanged,
      ),
    );
  }

  Future<void> _saveData() async {
    try {
      if (samplingDate.text.isEmpty || analysisDate.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("⚠️ Harap isi tanggal sampling & analisis")));
        return;
      }

      setState(() => loading = true);

      await ReportApi().update(widget.reportId, {
        "sampling_date": samplingDate.text,
        "analysis_date": analysisDate.text,
      });

      for (var row in rows) {
        if ((row["bahan"] ?? '').isEmpty) continue;

        final jenisId = testTypes
            .firstWhere((e) => e.name == row["jenis"],
                orElse: () => LookupItem(id: 0, name: ''))
            .id;
        final metodeId = methods
            .firstWhere((e) => e.name == row["metode"],
                orElse: () => LookupItem(id: 0, name: ''))
            .id;
        final standarId = standards
            .firstWhere((e) => e.name == row["standar"],
                orElse: () => LookupItem(id: 0, name: ''))
            .id;
        final unitId = units
            .firstWhere((e) => e.name == row["unit"],
                orElse: () => LookupItem(id: 0, name: ''))
            .id;

        if (row["id"] != null) {
          await TestApi().update(row["id"], {
            "report_id": widget.reportId,
            "bahan_pengujian": row["bahan"],
            "test_type_id": jenisId != 0 ? jenisId : null,
            "method_id": metodeId != 0 ? metodeId : null,
            "standard_id": standarId != 0 ? standarId : null,
            "description": row["deskripsi"],
            "result": row["hasil"],
            "unit_id": unitId != 0 ? unitId : null,
          });
        } else {
          await TestApi().create({
            "report_id": widget.reportId,
            "bahan_pengujian": row["bahan"],
            "test_type_id": jenisId != 0 ? jenisId : null,
            "method_id": metodeId != 0 ? metodeId : null,
            "standard_id": standarId != 0 ? standarId : null,
            "description": row["deskripsi"],
            "result": row["hasil"],
            "unit_id": unitId != 0 ? unitId : null,
          });
        }
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("✅ Data berhasil disimpan")));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("❌ Gagal simpan data: $e")));
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _finalizeReport() async {
    try {
      setState(() => loading = true);
      await ReportApi().update(widget.reportId, {"status_id": 3});
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("🚀 Laporan berhasil difinalisasi")));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("❌ Gagal finalisasi: $e")));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f6f9),
      appBar: AppBar(
        title: Text("Process Report #${widget.reportId} - ${widget.role}"),
        backgroundColor: Colors.teal[600],
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("🧪 Sampling Section",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal)),
                  _buildTextField("Tanggal Sampling", (v) {},
                      controller: samplingDate,
                      readOnly: true,
                      onTap: () => _selectDate(context, samplingDate)),
                  const SizedBox(height: 20),
                  const Text("🔬 Analysis Section",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal)),
                  _buildTextField("Tanggal Analisis", (v) {},
                      controller: analysisDate,
                      readOnly: true,
                      onTap: () => _selectDate(context, analysisDate)),
                  const SizedBox(height: 20),
                  const Text("📋 Data Hasil Analisis",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal)),
                  const SizedBox(height: 10),
                  Column(
                    children: [
                      for (int i = 0; i < rows.length; i++)
                        Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          elevation: 3,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Sample #${i + 1}",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 12),
                                _buildTextField("Bahan",
                                    (val) => rows[i]["bahan"] = val,
                                    controller: TextEditingController(
                                        text: rows[i]["bahan"])),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  decoration: InputDecoration(
                                    labelText: "Jenis",
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 14),
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                  ),
                                  value: rows[i]["jenis"].isNotEmpty
                                      ? rows[i]["jenis"]
                                      : null,
                                  items: testTypes
                                      .map((e) => DropdownMenuItem(
                                          value: e.name, child: Text(e.name)))
                                      .toList(),
                                  onChanged: (val) =>
                                      rows[i]["jenis"] = val ?? "",
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  decoration: InputDecoration(
                                    labelText: "Metode",
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 14),
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                  ),
                                  value: rows[i]["metode"].isNotEmpty
                                      ? rows[i]["metode"]
                                      : null,
                                  items: methods
                                      .map((e) => DropdownMenuItem(
                                          value: e.name, child: Text(e.name)))
                                      .toList(),
                                  onChanged: (val) =>
                                      rows[i]["metode"] = val ?? "",
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  decoration: InputDecoration(
                                    labelText: "Standar",
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 14),
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                  ),
                                  value: rows[i]["standar"].isNotEmpty
                                      ? rows[i]["standar"]
                                      : null,
                                  items: standards
                                      .map((e) => DropdownMenuItem(
                                          value: e.name, child: Text(e.name)))
                                      .toList(),
                                  onChanged: (val) =>
                                      rows[i]["standar"] = val ?? "",
                                ),
                                const SizedBox(height: 12),
                                _buildTextField(
                                    "Deskripsi",
                                    (val) => rows[i]["deskripsi"] = val,
                                    controller: TextEditingController(
                                        text: rows[i]["deskripsi"])),
                                const SizedBox(height: 12),
                                _buildTextField(
                                    "Hasil",
                                    (val) => rows[i]["hasil"] = val,
                                    controller: TextEditingController(
                                        text: rows[i]["hasil"])),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  decoration: InputDecoration(
                                    labelText: "Unit",
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 14),
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                  ),
                                  value: rows[i]["unit"].isNotEmpty
                                      ? rows[i]["unit"]
                                      : null,
                                  items: units
                                      .map((e) => DropdownMenuItem(
                                          value: e.name, child: Text(e.name)))
                                      .toList(),
                                  onChanged: (val) =>
                                      rows[i]["unit"] = val ?? "",
                                ),
                              ],
                            ),
                          ),
                        ),
                      OutlinedButton.icon(
                        onPressed: addRow,
                        icon: const Icon(Icons.add, color: Colors.teal),
                        label: const Text("Tambah Baris",
                            style: TextStyle(color: Colors.teal)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.teal),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text("Kembali"),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[500]),
                      ),
                      ElevatedButton.icon(
                        onPressed: _saveData,
                        icon: const Icon(Icons.save),
                        label: const Text("Simpan"),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal),
                      ),
                      ElevatedButton.icon(
                        onPressed: _finalizeReport,
                        icon: const Icon(Icons.verified),
                        label: const Text("Finalisasi"),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
