package hi.classwork.restaurant;

import jakarta.persistence.*;
import java.math.BigDecimal;

@Entity
@Table(name="Dishes")
public class Dish {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY)
    @Column(name="DishID")
    public Integer id;
    @Column(name="DishName")
    public String name;
    public String description;
    public BigDecimal price;
    @Column(name="CategoryID")
    public int category;
    @Column(name="IsAvailable")
    public boolean available;
}
