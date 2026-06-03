import UIKit

class ProductCellTableViewCell: UITableViewCell {

    @IBOutlet weak var cardView: UIView!
    
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var stockLabel: UILabel!
    @IBOutlet weak var priceContainerView: UIView!
    @IBOutlet weak var priceLabel: UILabel!
    
    @IBOutlet weak var productImageView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupStyle()
    }

    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        UIView.animate(withDuration: 0.15) {
            self.cardView.transform = highlighted
                ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
            self.cardView.alpha = highlighted ? 0.92 : 1.0
        }
    }

    private func setupStyle() {
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none

        cardView.layer.cornerRadius = 20
        cardView.backgroundColor = UIColor(named: "AppSurface") ?? .white
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.07
        cardView.layer.shadowOffset = CGSize(width: 0, height: 4)
        cardView.layer.shadowRadius = 14
        cardView.layer.masksToBounds = false

        productImageView.layer.cornerRadius = 14
        productImageView.clipsToBounds = true
        productImageView.contentMode = .scaleAspectFill
        productImageView.backgroundColor = UIColor(named: "AppPrimary")?.withAlphaComponent(0.10)
        productImageView.tintColor = UIColor(named: "AppPrimary")

        priceContainerView.layer.cornerRadius = 12
        priceContainerView.backgroundColor = UIColor(named: "AppPrimary")

        nameLabel.font = .systemFont(ofSize: 16, weight: .bold)
        nameLabel.textColor = UIColor(named: "AppSlate")

        categoryLabel.font = .systemFont(ofSize: 13, weight: .regular)
        categoryLabel.textColor = UIColor(named: "AppTextSecondary")

        stockLabel.font = .systemFont(ofSize: 12, weight: .semibold)

        priceLabel.font = .systemFont(ofSize: 13, weight: .bold)
        priceLabel.textColor = .white
    }

    func configure(nombre: String,
                   categoria: String,
                   precio: String,
                   stock: String,
                   stockOk: Bool,
                   imagePath: String?) {

        nameLabel.text = nombre
        categoryLabel.text = categoria
        priceLabel.text = precio
        stockLabel.text = stock
        stockLabel.textColor = stockOk
            ? UIColor(named: "AppSuccess")
            : UIColor(named: "AppDanger")

        if let imagePath = imagePath, !imagePath.isEmpty {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let url = docs.appendingPathComponent(imagePath)

            if let data = try? Data(contentsOf: url),
               let image = UIImage(data: data) {
                productImageView.image = image
                return
            }
        }

        let iconName: String
        switch categoria.lowercased() {
        case "electrónica", "electronica":
            iconName = "laptopcomputer"
        case "smartphones":
            iconName = "iphone"
        case "audio":
            iconName = "headphones"
        case "tablets":
            iconName = "ipad"
        default:
            iconName = "shippingbox.fill"
        }

        productImageView.image = UIImage(systemName: iconName)
    }
}
