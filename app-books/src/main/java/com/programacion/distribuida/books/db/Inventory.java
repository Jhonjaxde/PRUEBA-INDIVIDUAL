package com.programacion.distribuida.books.db;

import lombok.ToString;
import lombok.Getter;
import lombok.Setter;
import jakarta.persistence.*;


@Entity
@Table(name = "inventory")
@Getter
@Setter
@ToString(exclude = "book")
public class Inventory {
    @Id
    @OneToOne
    @JoinColumn(name = "book_isbn")
    private Book book;
    private Integer sold;
    private Integer supplied;

    private Integer version;

}
