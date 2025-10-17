import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/employee.dart';

class EmployeeRepository {
  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection('employees');

  Stream<List<Employee>> streamEmployees() {
    return _collection.orderBy('name').snapshots().map((snapshot) =>
        snapshot.docs
            .map((d) => Employee.fromMap(d.id, d.data()))
            .toList());
  }

  Future<void> addEmployee(Employee employee) async {
    await _collection.add(employee.toMap());
  }

  Future<void> updateEmployee(Employee employee) async {
    await _collection.doc(employee.id).update(employee.toMap());
  }

  Future<void> deleteEmployee(String id) async {
    await _collection.doc(id).delete();
  }
}


