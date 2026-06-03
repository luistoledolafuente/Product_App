import UIKit

class WelcomeViewController: UIViewController {

    

    @IBOutlet weak var startButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupButton()
    }

    func setupButton() {
        startButton.layer.cornerRadius = 27
        startButton.clipsToBounds = true
        startButton.setTitleColor(UIColor(named: "AppPrimary"), for: .normal)
        // Sombra
        startButton.layer.shadowColor = UIColor.black.cgColor
        startButton.layer.shadowOpacity = 0.2
        startButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        startButton.layer.shadowRadius = 10
        startButton.layer.masksToBounds = false
    }
    
    @IBAction func startTapped(_ sender: UIButton) {
    }

}
