import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../state/app_state.dart';

class PdfService {
  static Future<void> generateCoachReport(List<dynamic> history) async {
    final pdf = pw.Document();
    final state = AppState.instance;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("ATHLETE READINESS: COACH'S REPORT", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 24)),
                    pw.Text(DateTime.now().toString().split(' ')[0]),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text("Athlete: ${state.userEmail ?? 'N/A'}", style: pw.TextStyle(fontSize: 16)),
              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 20),
              
              pw.Text("CURRENT STATUS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
              pw.Bullet(text: "Readiness Score: ${state.readinessScore}"),
              pw.Bullet(text: "CNS Tap Score: ${state.cnsScore} (Baseline: ${state.cnsBaseline})"),
              pw.Bullet(text: "ACWR: ${state.acwr.toStringAsFixed(2)} (${state.trainingStatus})"),
              
              pw.SizedBox(height: 30),
              pw.Text("7-DAY HISTORY", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text("Date")),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text("Readiness")),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text("CNS Score")),
                    ],
                  ),
                  ...history.map((h) => pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(h['date']?.split('T')[0] ?? '--')),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(h['readiness_score']?.toString() ?? '--')),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(h['cns_score']?.toString() ?? '--')),
                    ],
                  )),
                ],
              ),
              
              pw.SizedBox(height: 40),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  "Generated for Professional Athlete Load Management.",
                  style: pw.TextStyle(color: PdfColors.grey, fontSize: 10),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }
}
