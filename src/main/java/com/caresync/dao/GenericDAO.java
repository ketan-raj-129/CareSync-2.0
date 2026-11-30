package com.caresync.dao;

import java.util.List;

/**
 * Generic DAO Interface demonstrating Interfaces and Generics.
 * @param <T> Model entity type
 */
public interface GenericDAO<T> {
    T getById(int id);
    List<T> getAll();
    boolean save(T entity);
    boolean update(T entity);
    boolean delete(int id);
}
