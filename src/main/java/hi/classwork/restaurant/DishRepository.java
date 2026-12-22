package hi.classwork.restaurant;

import org.springframework.data.jpa.repository.JpaRepository;

public interface DishRepository extends JpaRepository<Dish,Integer> {
    boolean existsByNameIgnoreCaseAndIdNot(String name,int id);
}
