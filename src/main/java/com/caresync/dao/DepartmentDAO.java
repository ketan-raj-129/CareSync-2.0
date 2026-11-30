package com.caresync.dao;

import com.caresync.model.Department;
import com.caresync.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DepartmentDAO {

    public List<Department> getAll() {
        List<Department> list = new ArrayList<>();
        String sql = "SELECT d.*, u.full_name as head_name FROM departments d " +
                     "LEFT JOIN doctors doc ON d.head_doctor_id = doc.doctor_id " +
                     "LEFT JOIN users u ON doc.user_id = u.user_id " +
                     "ORDER BY d.name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Department getById(int departmentId) {
        String sql = "SELECT d.*, u.full_name as head_name FROM departments d " +
                     "LEFT JOIN doctors doc ON d.head_doctor_id = doc.doctor_id " +
                     "LEFT JOIN users u ON doc.user_id = u.user_id " +
                     "WHERE d.department_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, departmentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSet(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean save(Department dept) {
        String sql = "INSERT INTO departments (name, code, description, head_doctor_id, location, phone, email, status) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, dept.getName());
            ps.setString(2, dept.getCode());
            ps.setString(3, dept.getDescription());
            if (dept.getHeadDoctorId() != null && dept.getHeadDoctorId() > 0) {
                ps.setInt(4, dept.getHeadDoctorId());
            } else {
                ps.setNull(4, Types.INTEGER);
            }
            ps.setString(5, dept.getLocation());
            ps.setString(6, dept.getPhone());
            ps.setString(7, dept.getEmail());
            ps.setString(8, dept.getStatus() != null ? dept.getStatus() : "ACTIVE");

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        dept.setDepartmentId(generatedKeys.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean update(Department dept) {
        String sql = "UPDATE departments SET name = ?, code = ?, description = ?, head_doctor_id = ?, " +
                     "location = ?, phone = ?, email = ?, status = ? WHERE department_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, dept.getName());
            ps.setString(2, dept.getCode());
            ps.setString(3, dept.getDescription());
            if (dept.getHeadDoctorId() != null && dept.getHeadDoctorId() > 0) {
                ps.setInt(4, dept.getHeadDoctorId());
            } else {
                ps.setNull(4, Types.INTEGER);
            }
            ps.setString(5, dept.getLocation());
            ps.setString(6, dept.getPhone());
            ps.setString(7, dept.getEmail());
            ps.setString(8, dept.getStatus());
            ps.setInt(9, dept.getDepartmentId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Department mapResultSet(ResultSet rs) throws SQLException {
        Department d = new Department();
        d.setDepartmentId(rs.getInt("department_id"));
        d.setName(rs.getString("name"));
        d.setCode(rs.getString("code"));
        d.setDescription(rs.getString("description"));
        int headDoc = rs.getInt("head_doctor_id");
        if (!rs.wasNull()) {
            d.setHeadDoctorId(headDoc);
        }
        d.setHeadDoctorName(rs.getString("head_name"));
        d.setLocation(rs.getString("location"));
        d.setPhone(rs.getString("phone"));
        d.setEmail(rs.getString("email"));
        d.setStatus(rs.getString("status"));
        d.setCreatedAt(rs.getTimestamp("created_at"));
        return d;
    }
}
