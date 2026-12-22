package hi.classwork.restaurant;

import java.math.BigDecimal;
import java.util.*;

class Rules {
    static void check(boolean ok,String message) {
        if (!ok) throw new IllegalArgumentException(message);
    }

    static void validate(Dish dish) {
        dish.name = Objects.toString(dish.name,"").trim();
        check(!dish.name.isEmpty() && dish.name.length()<=150,"Введите название до 150 символов");
        check(dish.description==null || dish.description.length()<=500,"Описание слишком длинное");
        check(dish.price!=null && dish.price.signum()>0 && dish.price.scale()<=2 &&
              dish.price.compareTo(new BigDecimal("99999.99"))<=0,"Укажите цену от 0,01 до 99 999,99 ₽");
    }

    static int quantity(int current,int delta) {
        long result = (long)current + delta;
        check(result>=0 && result<=20,"Допустимо до 20 порций одного блюда");
        return (int)result;
    }

    static List<String> next(String state) {
        return switch (state) {
            case "Новый" -> List.of("Готовится","Отменён");
            case "Готовится" -> List.of("Подан","Отменён");
            case "Подан" -> List.of("Оплачен");
            default -> List.of();
        };
    }
}
