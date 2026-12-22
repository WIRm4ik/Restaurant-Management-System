package hi.classwork.restaurant;

import org.junit.jupiter.api.Test;
import java.math.BigDecimal;
import static org.junit.jupiter.api.Assertions.*;

class RulesTest {
    @Test void quantityLimit() {
        assertEquals(20,Rules.quantity(19,1));
        assertEquals(0,Rules.quantity(1,-1));
        assertThrows(IllegalArgumentException.class,()->Rules.quantity(20,1));
        assertThrows(IllegalArgumentException.class,()->Rules.quantity(1,-2));
    }

    @Test void closedOrder() {
        assertTrue(Rules.next("Оплачен").isEmpty());
        assertFalse(Rules.next("Новый").contains("Оплачен"));
    }

    @Test void noNegativePrice() {
        Dish dish=new Dish();
        dish.name="Суп";
        dish.price=new BigDecimal("-1");
        assertThrows(IllegalArgumentException.class,()->Rules.validate(dish));
    }
}
