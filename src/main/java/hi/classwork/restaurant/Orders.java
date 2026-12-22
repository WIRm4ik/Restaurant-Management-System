package hi.classwork.restaurant;

import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.*;
import java.util.*;
import java.math.BigDecimal;
import static hi.classwork.restaurant.Rules.*;

@Service
@Transactional(isolation=Isolation.SERIALIZABLE)
public class Orders {
    private final JdbcTemplate db;
    private final DishRepository dishes;

    Orders(JdbcTemplate db,DishRepository dishes) {
        this.db=db;
        this.dishes=dishes;
    }

    public int checkout(int user,int table,String method,Map<Integer,Integer> cart) {
        check(!cart.isEmpty(),"Корзина пуста");
        check(List.of("Карта","Наличные").contains(method),"Укажите способ оплаты");
        check(db.update("UPDATE RestaurantTables SET TableStatus=N'Занят' WHERE TableID=? AND TableStatus=N'Свободен'",table)==1,"Столик уже занят. Выберите другой");
        int waiter=db.queryForObject("SELECT MIN(UserID) FROM Users JOIN Roles ON Users.RoleID=Roles.RoleID WHERE RoleName=N'Официант' AND IsActive=1",Integer.class);
        db.update("INSERT INTO Orders(TableID,WaiterID,CustomerID) VALUES(?,?,?)",table,waiter,user);
        int order=db.queryForObject("SELECT MAX(OrderID) FROM Orders WHERE TableID=? AND CustomerID=?",Integer.class,table,user);
        BigDecimal sum=BigDecimal.ZERO;
        for(var item:cart.entrySet()) {
            Dish d=dishes.findById(item.getKey()).orElseThrow();
            check(d.available,"Блюдо «"+d.name+"» больше недоступно. Удалите его из корзины");
            sum=sum.add(d.price.multiply(BigDecimal.valueOf(item.getValue())));
            db.update("INSERT INTO OrderItems(OrderID,DishID,Quantity,UnitPrice) VALUES(?,?,?,?)",order,d.id,item.getValue(),d.price);
        }
        check(sum.compareTo(new BigDecimal("99999999.99"))<=0,"Превышена максимальная сумма заказа");
        db.update("INSERT INTO Payments(OrderID,Amount,PaymentMethod,PaymentStatus) VALUES(?,?,?,N'Ожидает оплаты')",order,sum,method);
        return order;
    }

    public void change(int id,String status,int waiter) {
        var row=db.queryForMap("SELECT * FROM Orders WHERE OrderID=?",id);
        check(next((String)row.get("OrderStatus")).contains(status),"Переход невозможен. Обновите список заказов");
        check(db.queryForObject("SELECT COUNT(*) FROM Users u JOIN Roles r ON r.RoleID=u.RoleID WHERE UserID=? AND RoleName=N'Официант' AND IsActive=1",Integer.class,waiter)==1,"Выберите официанта");
        db.update("UPDATE Orders SET OrderStatus=?, WaiterID=? WHERE OrderID=?",status,waiter,id);
        if(next(status).isEmpty()) {
            db.update("UPDATE Payments SET PaymentStatus=?,PaymentDate=CURRENT_TIMESTAMP WHERE OrderID=?",status,id);
            db.update("UPDATE RestaurantTables SET TableStatus=N'Свободен' WHERE TableID=?",row.get("TableID"));
        }
    }

    public void book(int user,int table,java.time.LocalDateTime date,int guests,String note) {
        check(date!=null && date.isAfter(java.time.LocalDateTime.now()),"Укажите будущее время");
        check(guests>0 && guests<=db.queryForObject("SELECT Seats FROM RestaurantTables WHERE TableID=?",Integer.class,table),"Проверьте вместимость столика");
        check(note==null || note.length()<=500,"Комментарий слишком длинный");
        check(db.queryForObject("SELECT COUNT(*) FROM Reservations WHERE TableID=? AND ReservationStatus<>N'Отменена' AND ReservationDate>? AND ReservationDate<?",Integer.class,table,date.minusHours(2),date.plusHours(2))==0,"На это время уже есть бронь. Интервал между бронями — 2 часа");
        db.update("INSERT INTO Reservations(CustomerID,TableID,ReservationDate,GuestCount,Note) VALUES(?,?,?,?,?)",user,table,date,guests,note);
    }
}
