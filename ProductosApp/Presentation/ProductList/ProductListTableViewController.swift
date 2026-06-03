import UIKit

class ProductListTableViewController: UITableViewController {

    private let repository = ProductRepository()
    private var productos: [Producto] = []
    private var productosFiltrados: [Producto] = []
    private var isSearching = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupSearch()
        loadProductos()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadProductos()
    }

    private func setupUI() {
        title = "Productos"
        view.backgroundColor = UIColor(named: "AppBG")
        tableView.backgroundColor = UIColor(named: "AppBG")
        tableView.separatorStyle = .none
        tableView.contentInset = UIEdgeInsets(top: 12, left: 0, bottom: 24, right: 0)
        tableView.rowHeight = 108
        tableView.estimatedRowHeight = 108

        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(named: "AppBG")
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor(named: "AppSlate") ?? .black,
            .font: UIFont.systemFont(ofSize: 34, weight: .bold)
        ]
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor(named: "AppSlate") ?? .black
        ]

        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(didTapAdd)
        )
        navigationItem.rightBarButtonItem?.tintColor = UIColor(named: "AppPrimary")
    }

    private func setupSearch() {
        let search = UISearchController(searchResultsController: nil)
        search.searchResultsUpdater = self
        search.obscuresBackgroundDuringPresentation = false
        search.searchBar.placeholder = "Buscar productos..."
        search.searchBar.searchBarStyle = .minimal
        search.searchBar.tintColor = UIColor(named: "AppPrimary")
        navigationItem.searchController = search
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }

    private func loadProductos() {
        productos = repository.fetchAll()
        tableView.reloadData()
    }

    private func currentData() -> [Producto] {
        isSearching ? productosFiltrados : productos
    }

    @objc private func didTapAdd() {
        performSegue(withIdentifier: "showProductDetail", sender: nil)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showProductDetail",
           let destination = segue.destination as? ProductDetailViewController,
           let producto = sender as? Producto {
            destination.productoEditar = producto
        }
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        currentData().count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ProductCell", for: indexPath) as? ProductCellTableViewCell else {
            return UITableViewCell()
        }

        let producto = currentData()[indexPath.row]
        let precioFormateado = String(format: "$%.2f", producto.precio)
        let stockTexto = producto.stock > 0 ? "Stock: \(producto.stock) disponibles" : "Sin stock"

        cell.configure(
            nombre: producto.nombre ?? "",
            categoria: producto.categoria ?? "",
            precio: precioFormateado,
            stock: stockTexto,
            stockOk: producto.stock > 0,
            imagePath: producto.imagenUrl
        )

        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let producto = currentData()[indexPath.row]
        performSegue(withIdentifier: "showProductDetail", sender: producto)
    }

    override func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let producto = currentData()[indexPath.row]

        let deleteAction = UIContextualAction(style: .destructive, title: "Eliminar") { [weak self] _, _, completion in
            self?.repository.delete(producto: producto)
            self?.loadProductos()
            completion(true)
        }

        deleteAction.backgroundColor = UIColor(named: "AppDanger")
        deleteAction.image = UIImage(systemName: "trash.fill")

        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}

extension ProductListTableViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        let query = searchController.searchBar.text ?? ""

        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            isSearching = false
            productosFiltrados = []
        } else {
            isSearching = true
            productosFiltrados = repository.search(query: query)
        }

        tableView.reloadData()
    }
}
