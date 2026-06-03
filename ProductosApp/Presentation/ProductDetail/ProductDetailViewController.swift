import UIKit
import PhotosUI
import UserNotifications

class ProductDetailViewController: UIViewController {

    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var contentView: UIView!
    @IBOutlet weak var productImageView: UIImageView!
    @IBOutlet weak var selectImageButton: UIButton!
    @IBOutlet weak var nombreTextField: UITextField!
    @IBOutlet weak var precioTextField: UITextField!
    @IBOutlet weak var stockTextField: UITextField!
    @IBOutlet weak var categoriaTextField: UITextField!
    @IBOutlet weak var saveButton: UIButton!

    private let repository = ProductRepository()
    var productoEditar: Producto?
    private var selectedImage: UIImage?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupKeyboard()
        loadDataIfNeeded()
    }

    private func setupUI() {
        view.backgroundColor = UIColor(named: "AppBG")
        title = productoEditar == nil ? "Nuevo Producto" : "Editar Producto"

        navigationController?.navigationBar.tintColor = UIColor(named: "AppPrimary")

        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true

        productImageView.layer.cornerRadius = 20
        productImageView.clipsToBounds = true
        productImageView.contentMode = .scaleAspectFill
        productImageView.backgroundColor = UIColor(named: "AppPrimary")?.withAlphaComponent(0.08)
        productImageView.tintColor = UIColor(named: "AppPrimary")
        productImageView.image = UIImage(systemName: "photo")

        var imageConfig = UIButton.Configuration.tinted()
        imageConfig.title = "Seleccionar imagen"
        imageConfig.image = UIImage(systemName: "photo.on.rectangle")
        imageConfig.imagePadding = 8
        imageConfig.baseForegroundColor = UIColor(named: "AppPrimary")
        imageConfig.baseBackgroundColor = UIColor(named: "AppPrimary")?.withAlphaComponent(0.10)
        imageConfig.cornerStyle = .capsule
        selectImageButton.configuration = imageConfig

        styleTextField(nombreTextField, placeholder: "Ej: MacBook Pro M3", keyboard: .default)
        styleTextField(precioTextField, placeholder: "Ej: 2499.00", keyboard: .decimalPad)
        styleTextField(stockTextField, placeholder: "Ej: 12", keyboard: .numberPad)
        styleTextField(categoriaTextField, placeholder: "Ej: Electrónica", keyboard: .default)

        var saveConfig = UIButton.Configuration.filled()
        saveConfig.title = productoEditar == nil ? "Agregar Producto" : "Guardar Cambios"
        saveConfig.baseBackgroundColor = UIColor(named: "AppPrimary")
        saveConfig.baseForegroundColor = .white
        saveConfig.cornerStyle = .large
        saveConfig.contentInsets = NSDirectionalEdgeInsets(top: 18, leading: 24, bottom: 18, trailing: 24)
        saveButton.configuration = saveConfig

        saveButton.layer.shadowColor = UIColor(named: "AppPrimary")?.cgColor
        saveButton.layer.shadowOpacity = 0.25
        saveButton.layer.shadowOffset = CGSize(width: 0, height: 8)
        saveButton.layer.shadowRadius = 14
    }

    private func styleTextField(_ textField: UITextField, placeholder: String, keyboard: UIKeyboardType) {
        textField.placeholder = placeholder
        textField.keyboardType = keyboard
        textField.backgroundColor = UIColor(named: "AppSurface") ?? .white
        textField.layer.cornerRadius = 14
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.systemGray5.cgColor
        textField.font = .systemFont(ofSize: 16, weight: .regular)
        textField.textColor = UIColor(named: "AppSlate")
        textField.tintColor = UIColor(named: "AppPrimary")
        textField.delegate = self

        let leftPadding = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 54))
        textField.leftView = leftPadding
        textField.leftViewMode = .always
    }

    private func loadDataIfNeeded() {
        guard let producto = productoEditar else { return }

        nombreTextField.text = producto.nombre ?? ""
        precioTextField.text = String(producto.precio)
        stockTextField.text = String(producto.stock)
        categoriaTextField.text = producto.categoria ?? ""

        if let imagePath = producto.imagenUrl, !imagePath.isEmpty {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let url = docs.appendingPathComponent(imagePath)

            if let data = try? Data(contentsOf: url),
               let image = UIImage(data: data) {
                productImageView.image = image
                selectedImage = image
            }
        }
    }

    @IBAction func selectImageTapped(_ sender: UIButton) {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }

    @IBAction func saveTapped(_ sender: UIButton) {
        guard
                let nombre = nombreTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                !nombre.isEmpty,
                let precioTexto = precioTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                let precio = Double(precioTexto),
                let stockTexto = stockTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                let stock = Int64(stockTexto),
                let categoria = categoriaTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                !categoria.isEmpty
            else {
                showAlert(title: "Campos inválidos", message: "Completa correctamente todos los campos.")
                return
            }

            var imageFileName: String? = productoEditar?.imagenUrl

            if let selectedImage = selectedImage {
                imageFileName = saveImageToDocuments(selectedImage)
            }

            if let producto = productoEditar {
                repository.update(
                    producto: producto,
                    nombre: nombre,
                    precio: precio,
                    stock: stock,
                    categoria: categoria,
                    imagenUrl: imageFileName
                )

                scheduleNotification(
                    title: "Producto actualizado",
                    body: "\(nombre) fue actualizado correctamente."
                )
            } else {
                repository.create(
                    nombre: nombre,
                    precio: precio,
                    stock: stock,
                    categoria: categoria,
                    imagenUrl: imageFileName
                )

                scheduleNotification(
                    title: "Producto guardado",
                    body: "\(nombre) fue agregado correctamente."
                )
            }

            if stock == 0 {
                scheduleNotification(
                    title: "Producto sin stock",
                    body: "\(nombre) se quedó sin stock."
                )
            }

            navigationController?.popViewController(animated: true)
    }
    
    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private func saveImageToDocuments(_ image: UIImage) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }

        let fileName = UUID().uuidString + ".jpg"
        let url = getDocumentsDirectory().appendingPathComponent(fileName)

        do {
            try data.write(to: url)
            return fileName
        } catch {
            print("Error guardando imagen:", error)
            return nil
        }
    }
    
    private func scheduleNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.badge = 1

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error programando notificación: \(error.localizedDescription)")
            }
        }
    }

    private func setupKeyboard() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard
            let info = notification.userInfo,
            let keyboardFrame = info[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
        else { return }

        scrollView.contentInset.bottom = keyboardFrame.height + 20
        scrollView.verticalScrollIndicatorInsets.bottom = keyboardFrame.height + 20
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

extension ProductDetailViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case nombreTextField:
            precioTextField.becomeFirstResponder()
        case precioTextField:
            stockTextField.becomeFirstResponder()
        case stockTextField:
            categoriaTextField.becomeFirstResponder()
        default:
            textField.resignFirstResponder()
        }
        return true
    }
}

extension ProductDetailViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        dismiss(animated: true)

        guard let provider = results.first?.itemProvider,
              provider.canLoadObject(ofClass: UIImage.self) else { return }

        provider.loadObject(ofClass: UIImage.self) { [weak self] image, _ in
            DispatchQueue.main.async {
                guard let uiImage = image as? UIImage else { return }
                self?.selectedImage = uiImage
                self?.productImageView.image = uiImage
            }
        }
    }
}

