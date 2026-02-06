package com.programacion.distribuida.customers.repo;


import com.programacion.distribuida.customers.db.Customer;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
@Transactional
public interface CustomersRepo extends JpaRepository<Customer, Integer> {
}
