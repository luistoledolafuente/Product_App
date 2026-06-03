import CoreData

final class ProductRepository {

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = CoreDataStack.shared.context) {
        self.context = context
    }

    func fetchAll() -> [Producto] {
        let request: NSFetchRequest<Producto> = Producto.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "nombre", ascending: true)
        ]

        do {
            return try context.fetch(request)
        } catch {
            print("Error obteniendo productos: \(error.localizedDescription)")
            return []
        }
    }

    func create(nombre: String, precio: Double, stock: Int64, categoria: String, imagenUrl: String? = nil) {
        let producto = Producto(context: context)
        producto.idProducto = Int64(Date().timeIntervalSince1970 * 1000)
        producto.nombre = nombre
        producto.precio = precio
        producto.stock = stock
        producto.categoria = categoria
        producto.imagenUrl = imagenUrl

        save()
    }

    func update(producto: Producto, nombre: String, precio: Double, stock: Int64, categoria: String, imagenUrl: String? = nil) {
        producto.nombre = nombre
        producto.precio = precio
        producto.stock = stock
        producto.categoria = categoria
        producto.imagenUrl = imagenUrl

        save()
    }

    func delete(producto: Producto) {
        context.delete(producto)
        save()
    }

    func search(query: String) -> [Producto] {
        let request: NSFetchRequest<Producto> = Producto.fetchRequest()
        request.predicate = NSPredicate(
            format: "nombre CONTAINS[cd] %@ OR categoria CONTAINS[cd] %@",
            query, query
        )
        request.sortDescriptors = [
            NSSortDescriptor(key: "nombre", ascending: true)
        ]

        do {
            return try context.fetch(request)
        } catch {
            print("Error buscando productos: \(error.localizedDescription)")
            return []
        }
    }

    private func save() {
        do {
            try context.save()
        } catch {
            print("Error guardando producto: \(error.localizedDescription)")
        }
    }
}
