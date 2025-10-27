
import Foundation
import PDFKit
import UIKit

class PDFGenerator {

    static func generateTaskReport(
        task: Task,
        assignedUserName: String,
        ownerName: String
    ) -> Data? {
        // A4 boyutu (595x842 points)
        let pageWidth: CGFloat = 595
        let pageHeight: CGFloat = 842
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let data = renderer.pdfData { context in
            context.beginPage()

            var yPosition: CGFloat = 60
            let leftMargin: CGFloat = 60
            let rightMargin: CGFloat = 60
            let contentWidth = pageWidth - leftMargin - rightMargin

            // Başlık
            let titleText = "GÖREV RAPORU"
            let titleFont = UIFont.boldSystemFont(ofSize: 28)
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: titleFont,
                .foregroundColor: UIColor(red: 0.0, green: 0.47, blue: 0.84, alpha: 1.0)
            ]
            let titleSize = titleText.size(withAttributes: titleAttributes)
            let titleX = (pageWidth - titleSize.width) / 2
            titleText.draw(at: CGPoint(x: titleX, y: yPosition), withAttributes: titleAttributes)
            yPosition += titleSize.height + 30

            // Ayırıcı çizgi
            drawLine(at: yPosition, from: leftMargin, to: pageWidth - rightMargin, in: context.cgContext)
            yPosition += 30

            // Rapor Tarihi
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd.MM.yyyy HH:mm"
            let reportDate = "Rapor Tarihi: \(dateFormatter.string(from: Date()))"
            yPosition = drawText(reportDate, at: yPosition, leftMargin: leftMargin, font: UIFont.systemFont(ofSize: 12), color: .gray)
            yPosition += 20

            // Görev Bilgileri Başlığı
            yPosition = drawSectionHeader("GÖREV BİLGİLERİ", at: yPosition, leftMargin: leftMargin)
            yPosition += 15

            // Görev Başlığı
            yPosition = drawField("Görev Başlığı:", value: task.title, at: yPosition, leftMargin: leftMargin, contentWidth: contentWidth)
            yPosition += 10

            // Durum
            yPosition = drawField("Durum:", value: task.status.rawValue, at: yPosition, leftMargin: leftMargin, contentWidth: contentWidth)
            yPosition += 10

            // Öncelik
            let priorityText = String(repeating: "⭐️", count: task.priority)
            yPosition = drawField("Öncelik:", value: "\(task.priority)/5 \(priorityText)", at: yPosition, leftMargin: leftMargin, contentWidth: contentWidth)
            yPosition += 10

            // Kategori
            yPosition = drawField("Kategori:", value: task.category.rawValue, at: yPosition, leftMargin: leftMargin, contentWidth: contentWidth)
            yPosition += 10

            // SLA Tarihi
            let slaDate = dateFormatter.string(from: task.slaTime)
            yPosition = drawField("Son Teslim Tarihi:", value: slaDate, at: yPosition, leftMargin: leftMargin, contentWidth: contentWidth)
            yPosition += 10

            // Oluşturulma Tarihi
            let createdDate = dateFormatter.string(from: task.createdAt)
            yPosition = drawField("Oluşturulma Tarihi:", value: createdDate, at: yPosition, leftMargin: leftMargin, contentWidth: contentWidth)
            yPosition += 10

            // Güncellenme Tarihi
            let updatedDate = dateFormatter.string(from: task.updatedAt)
            yPosition = drawField("Son Güncelleme:", value: updatedDate, at: yPosition, leftMargin: leftMargin, contentWidth: contentWidth)
            yPosition += 25

            // Sorumlular Başlığı
            yPosition = drawSectionHeader("Sorumlular", at: yPosition, leftMargin: leftMargin)
            yPosition += 15

            // Atanan Kişi
            yPosition = drawField("Atanan Kişi:", value: assignedUserName, at: yPosition, leftMargin: leftMargin, contentWidth: contentWidth)
            yPosition += 10

            // Görev Sahibi
            yPosition = drawField("Görev Sahibi:", value: ownerName, at: yPosition, leftMargin: leftMargin, contentWidth: contentWidth)
            yPosition += 25

            // Konum Bilgileri
            yPosition = drawSectionHeader("Konum Bilgileri", at: yPosition, leftMargin: leftMargin)
            yPosition += 15

            let locationText = "Enlem: \(String(format: "%.6f", task.locationLat)), Boylam: \(String(format: "%.6f", task.locationLong))"
            yPosition = drawField("Koordinatlar:", value: locationText, at: yPosition, leftMargin: leftMargin, contentWidth: contentWidth)
            yPosition += 25

            // Açıklama
            yPosition = drawSectionHeader("GÖREV AÇIKLAMASI", at: yPosition, leftMargin: leftMargin)
            yPosition += 15

            let descriptionText = task.taskDescription.isEmpty ? "Açıklama girilmemiş" : task.taskDescription
            yPosition = drawMultilineText(descriptionText, at: yPosition, leftMargin: leftMargin, contentWidth: contentWidth)

            // Alt bilgi
            let footer = "Taskflow"
            let footerFont = UIFont.italicSystemFont(ofSize: 10)
            let footerAttributes: [NSAttributedString.Key: Any] = [
                .font: footerFont,
                .foregroundColor: UIColor.gray
            ]
            let footerSize = footer.size(withAttributes: footerAttributes)
            let footerX = (pageWidth - footerSize.width) / 2
            let footerY = pageHeight - 60
            footer.draw(at: CGPoint(x: footerX, y: footerY), withAttributes: footerAttributes)
        }

        return data
    }

    // Yardımcı fonksiyonlar
    private static func drawLine(at y: CGFloat, from x1: CGFloat, to x2: CGFloat, in context: CGContext) {
        context.saveGState()
        context.setStrokeColor(UIColor.lightGray.cgColor)
        context.setLineWidth(1.0)
        context.move(to: CGPoint(x: x1, y: y))
        context.addLine(to: CGPoint(x: x2, y: y))
        context.strokePath()
        context.restoreGState()
    }

    private static func drawSectionHeader(_ text: String, at y: CGFloat, leftMargin: CGFloat) -> CGFloat {
        let font = UIFont.boldSystemFont(ofSize: 16)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: UIColor.black
        ]
        let size = text.size(withAttributes: attributes)
        text.draw(at: CGPoint(x: leftMargin, y: y), withAttributes: attributes)
        return y + size.height
    }

    private static func drawText(_ text: String, at y: CGFloat, leftMargin: CGFloat, font: UIFont, color: UIColor) -> CGFloat {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color
        ]
        let size = text.size(withAttributes: attributes)
        text.draw(at: CGPoint(x: leftMargin, y: y), withAttributes: attributes)
        return y + size.height
    }

    private static func drawField(_ label: String, value: String, at y: CGFloat, leftMargin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        let labelFont = UIFont.boldSystemFont(ofSize: 12)
        let valueFont = UIFont.systemFont(ofSize: 12)

        let labelAttributes: [NSAttributedString.Key: Any] = [
            .font: labelFont,
            .foregroundColor: UIColor.darkGray
        ]

        let valueAttributes: [NSAttributedString.Key: Any] = [
            .font: valueFont,
            .foregroundColor: UIColor.black
        ]

        let labelSize = label.size(withAttributes: labelAttributes)
        label.draw(at: CGPoint(x: leftMargin, y: y), withAttributes: labelAttributes)

        let valueX = leftMargin + labelSize.width + 10
        let valueWidth = contentWidth - labelSize.width - 10
        let valueRect = CGRect(x: valueX, y: y, width: valueWidth, height: 1000)
        let valueSize = value.boundingRect(
            with: CGSize(width: valueWidth, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin],
            attributes: valueAttributes,
            context: nil
        )

        value.draw(in: valueRect, withAttributes: valueAttributes)

        return y + max(labelSize.height, valueSize.height)
    }

    private static func drawMultilineText(_ text: String, at y: CGFloat, leftMargin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: 12)

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 4
        paragraphStyle.alignment = .left

        let fullAttributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: UIColor.black,
            .paragraphStyle: paragraphStyle
        ]

        let textRect = CGRect(x: leftMargin, y: y, width: contentWidth, height: 1000)
        let textSize = text.boundingRect(
            with: CGSize(width: contentWidth, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: fullAttributes,
            context: nil
        )

        text.draw(in: textRect, withAttributes: fullAttributes)

        return y + textSize.height
    }
}
