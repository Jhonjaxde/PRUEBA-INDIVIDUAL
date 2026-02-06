package com.programacion.distribuida.books.rest;

import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

import com.programacion.distribuida.books.clients.CustomersRestClient;
import com.programacion.distribuida.books.db.Book;
import com.programacion.distribuida.books.dto.AuthorDto;
import com.programacion.distribuida.books.dto.BookDto;
import com.programacion.distribuida.books.repo.BookRepository;

import com.programacion.distribuida.books.clients.AuthorRestClient;
import io.smallrye.mutiny.Multi;
import io.smallrye.stork.Stork;
import io.smallrye.stork.api.Service;
import io.smallrye.stork.api.ServiceInstance;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.inject.Inject;
import jakarta.ws.rs.Consumes;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.PathParam;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import org.eclipse.microprofile.rest.client.inject.RestClient;
import org.jboss.logging.Logger;
import org.modelmapper.ModelMapper;

@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
@Path("/books")
@ApplicationScoped

public class BookRest {

    private static final Logger LOG = Logger.getLogger(BookRest.class);

    @Inject
    BookRepository bookRepository;

    @Inject
    ModelMapper mapper;

    @Inject
    @RestClient
    AuthorRestClient authorRestClient;

    @Inject
    @RestClient
    CustomersRestClient customersRestClient;

    AtomicInteger index = new AtomicInteger(0);
    @GET
    @Path("/test2")
    public List<Object> test2() {
        return  customersRestClient.findAll();
    }

    @GET
    @Path("/{isbn}")
    public Response findByIsbn(@PathParam("isbn") String isbn) {

        return bookRepository.findByIdOptional(isbn)
                .map(book -> {
                    System.out.println("Buscando autores para el libro con ISBN: " + isbn);
                    var authors = authorRestClient.findByBook(isbn);
                    var dto = new BookDto();

                    mapper.map(book, dto);
                    dto.setAuthors(authors);
                    return Response.ok(dto).build();
                })
                .orElse(Response.status(Response.Status.NOT_FOUND).build());

    }

    @GET
    @Path("/")
    public List<BookDto> findAll() {
        return bookRepository.streamAll()
                .map(book -> {
                            BookDto dto = new BookDto();
                            mapper.map(book, dto);
                            return dto;
                        }
                ).map(book -> {
                            var authors = authorRestClient.findByBook(book.getIsbn());
                            book.setAuthors(List.of());
                            book.setAuthors(authors);
                            return book;
                        }
                ).toList();
    }

    @GET
    @Path("/test")
    public Response test() {
        Stork stork = Stork.getInstance();


        //--------------------- imprimir el contenido del registro:
        Map<String, Service> services = stork.getServices();

        services.entrySet().forEach(it -> {
            String key = it.getKey();
            Service service = it.getValue();
            System.out.println("--grupo: " + key);
            Multi<ServiceInstance> instances = service.getInstances()
                    .onItem()
                    .transformToMulti(items -> Multi.createFrom()
                            .iterable(items));

        });
        //--------------------- buscar un servico, seleccionar instancia, balancear:

        Service service = stork.getService("authors-api");
        List<ServiceInstance> instances = service.getInstances().await().indefinitely();

        int curlIndex = index.getAndIncrement() % instances.size();
        var instancia = instances.get(curlIndex);
        System.out.println("   -> instancia: " + instancia.getHost() + ":" + instancia.getPort());


        return Response.ok("ok").build();
    }



}
