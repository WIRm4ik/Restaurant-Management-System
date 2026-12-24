package hi.classwork.restaurant;

import jakarta.servlet.http.*;
import org.springframework.dao.*;
import org.springframework.http.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.*;
import java.util.*;
import java.time.LocalDateTime;
import static hi.classwork.restaurant.Rules.*;

@RestController
@RequestMapping("/api")
public class RestaurantController {
    private final JdbcTemplate db;
    private final DishRepository dishes;
    private final Orders service;
    private final BCryptPasswordEncoder encoder=new BCryptPasswordEncoder();

    RestaurantController(JdbcTemplate db,DishRepository dishes,Orders service) {
        this.db=db;
        this.dishes=dishes;
        this.service=service;
    }

    record Account(int id,String name,String role) {}
    record Login(String email,String password) {}
    record Registration(String name,String email,String password,String confirmation) {}
    record Cart(int dish,int delta) {}
    record Checkout(int table,String method) {}
    record Update(int id,String status,int waiter) {}
    record Booking(int table,LocalDateTime date,int guests,String note) {}

    static class Denied extends RuntimeException {}

    private Account access(HttpSession session,String... roles) {
        Account user=(Account)session.getAttribute("user");
        if(user==null || roles.length>0 && !Arrays.asList(roles).contains(user.role())) throw new Denied();
        return user;
    }

    @SuppressWarnings("unchecked")
    private Map<Integer,Integer> cart(HttpSession session) {
        return (Map<Integer,Integer>)session.getAttribute("cart");
    }

    @PostMapping("/login")
    public Account login(@RequestBody Login input,HttpServletRequest request) {
        String fail="Неверная почта или пароль";
        check(input.email()!=null && input.password()!=null,fail);
        var users=db.queryForList("SELECT * FROM Users u JOIN Roles r ON r.RoleID=u.RoleID WHERE LOWER(Email)=? AND IsActive=1",input.email().trim().toLowerCase(Locale.ROOT));
        check(users.size()==1 && encoder.matches(input.password(),(String)users.get(0).get("PasswordHash")),fail);
        var row=users.get(0);
        Account user=new Account((int)row.get("UserID"),(String)row.get("FullName"),(String)row.get("RoleName"));
        return startSession(user,request);
    }

    @PostMapping("/register")
    public Account register(@RequestBody Registration input,HttpServletRequest request) {
        String name=Objects.toString(input.name(),"").strip();
        String email=Objects.toString(input.email(),"").strip().toLowerCase(Locale.ROOT);
        String password=input.password();
        check(!name.isBlank() && name.length()<=200,"Введите имя длиной до 200 символов");
        check(email.length()<=200 && email.matches("[^\\s@]+@[^\\s@.]+(?:\\.[^\\s@.]+)+"),"Введите корректную почту");
        check(password!=null && !password.isBlank() && password.codePointCount(0,password.length())>=8,
              "Пароль должен содержать не менее 8 символов");
        check(password.getBytes(java.nio.charset.StandardCharsets.UTF_8).length<=72,"Пароль слишком длинный. Максимум 72 байта");
        check(password.equals(input.confirmation()),"Пароли не совпадают");
        try {
            int id=db.queryForObject("""
                INSERT INTO Users (FullName,Email,PasswordHash,RoleID)
                OUTPUT INSERTED.UserID
                SELECT ?,?,?,RoleID FROM Roles WHERE RoleName=N'Клиент'
                """,Integer.class,name,email,encoder.encode(password));
            return startSession(new Account(id,name,"Клиент"),request);
        } catch (DuplicateKeyException e) {
            throw new IllegalArgumentException("Эта почта уже зарегистрирована. Войдите в аккаунт");
        }
    }

    private Account startSession(Account user,HttpServletRequest request) {
        if(request.getSession(false)!=null) request.getSession().invalidate();
        HttpSession session=request.getSession();
        session.setAttribute("user",user);
        session.setAttribute("cart",new LinkedHashMap<Integer,Integer>());
        return user;
    }

    @PostMapping("/logout")
    public void logout(HttpSession session) {
        session.invalidate();
    }

    private List<Map<String,Object>> rows(String sql,Object... params) {
        var result=db.queryForList(sql,params);
        return result.stream().map(row->{
            Map<String,Object> normalized=new LinkedHashMap<>();
            row.forEach((key,value)->normalized.put(key.toLowerCase(Locale.ROOT),value));
            return normalized;
        }).toList();
    }

    @GetMapping("/state")
    public Map<String,Object> state(HttpSession session) {
        Map<String,Object> data=new HashMap<>();
        Account user=(Account)session.getAttribute("user");
        data.put("user",user);
        data.put("categories",rows("SELECT * FROM Categories ORDER BY CategoryName"));
        data.put("dishes",dishes.findAll().stream().filter(d->d.available || user!=null && user.role().equals("Администратор")).sorted(Comparator.comparing(d->d.name)).toList());
        if(user==null) return data;
        boolean client=user.role().equals("Клиент");
        Object[] args=client?new Object[]{user.id()}:new Object[0];
        String filter=client?" WHERE o.CustomerID=?":"";
        data.put("cart",new LinkedHashMap<>(cart(session)));
        data.put("tables",rows("SELECT * FROM RestaurantTables ORDER BY TableNumber"));
        data.put("orders",rows("""
            SELECT o.OrderID,o.OrderStatus,o.CreatedAt,o.WaiterID,t.TableNumber,u.FullName,w.FullName AS waiter,
            p.Amount,p.PaymentMethod,p.PaymentStatus FROM Orders o
            JOIN RestaurantTables t ON o.TableID=t.TableID
            JOIN Users u ON o.CustomerID=u.UserID JOIN Users w ON o.WaiterID=w.UserID
            JOIN Payments p ON o.OrderID=p.OrderID
            """+filter+" ORDER BY o.OrderID DESC",args));
        data.put("items",rows("""
            SELECT i.OrderID,i.Quantity,i.UnitPrice,d.DishName FROM OrderItems i JOIN Orders o ON o.OrderID=i.OrderID
            JOIN Dishes d ON d.DishID=i.DishID
            """+filter,args));
        data.put("bookings",rows("""
            SELECT o.*,u.FullName,t.TableNumber FROM Reservations o JOIN RestaurantTables t ON o.TableID=t.TableID
            JOIN Users u ON o.CustomerID=u.UserID
            """+filter+" ORDER BY o.ReservationDate DESC",args));
        if(!client) data.put("waiters",rows("SELECT UserID,FullName FROM Users u JOIN Roles r ON r.RoleID=u.RoleID WHERE RoleName=N'Официант' AND IsActive=1"));
        if(user.role().equals("Администратор")) {
            data.put("database",db.execute((org.springframework.jdbc.core.ConnectionCallback<String>)c->c.getMetaData().getDatabaseProductName()+" · "+c.getCatalog()));
            Map<String,Integer> counts=new LinkedHashMap<>();
            for(String name:List.of("Roles","Users","Categories","Dishes","RestaurantTables","Reservations","Orders","OrderItems","Payments"))
                counts.put(name,db.queryForObject("SELECT COUNT(*) FROM "+name,Integer.class));
            data.put("counts",counts);
        }
        return data;
    }

    @PostMapping("/dishes")
    public Dish save(@RequestBody Dish dish,HttpSession session) {
        access(session,"Администратор");
        validate(dish);
        check(dish.id==null || dishes.existsById(dish.id),"Блюдо не найдено");
        check(!dishes.existsByNameIgnoreCaseAndIdNot(dish.name,dish.id==null?0:dish.id),"Такое название уже есть в меню");
        check(db.queryForObject("SELECT COUNT(*) FROM Categories WHERE CategoryID=?",Integer.class,dish.category)==1,"Нет такой категории");
        return dishes.save(dish);
    }

    @PostMapping("/cart")
    public void add(@RequestBody Cart item,HttpSession session) {
        access(session,"Клиент");
        var basket=cart(session);
        synchronized(basket) {
            if(item.delta()>0) check(dishes.findById(item.dish()).orElseThrow().available,"Блюдо недоступно");
            int count=quantity(basket.getOrDefault(item.dish(),0),item.delta());
            if(count==0) basket.remove(item.dish());
            else basket.put(item.dish(),count);
        }
    }

    @PostMapping("/checkout")
    public int checkout(@RequestBody Checkout input,HttpSession session) {
        Account user=access(session,"Клиент");
        var basket=cart(session);
        synchronized(basket) {
            int id=service.checkout(user.id(),input.table(),input.method(),basket);
            basket.clear();
            return id;
        }
    }

    @PostMapping("/orders")
    public void update(@RequestBody Update input,HttpSession session) {
        Account user=access(session,"Администратор","Менеджер","Официант");
        if(user.role().equals("Официант")) {
            if(input.waiter()!=user.id() || input.status().equals("Отменён") ||
                db.queryForObject("SELECT COUNT(*) FROM Orders WHERE OrderID=? AND WaiterID=?",Integer.class,input.id(),user.id())==0) throw new Denied();
        }
        service.change(input.id(),input.status(),input.waiter());
    }

    @PostMapping("/book")
    public void book(@RequestBody Booking input,HttpSession session) {
        service.book(access(session,"Клиент").id(),input.table(),input.date(),input.guests(),input.note());
    }

    @PostMapping("/reservations")
    public void reservation(@RequestBody Update input,HttpSession session) {
        access(session,"Администратор","Менеджер");
        check(List.of("Подтверждена","Отменена").contains(input.status()),"Недопустимый статус");
        check(db.update("UPDATE Reservations SET ReservationStatus=? WHERE ReservationID=? AND ReservationStatus=N'Ожидает подтверждения'",input.status(),input.id())==1,"Заявку уже обработали");
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String,String>> error(Exception e) {
        if(e instanceof Denied) return ResponseEntity.status(403).body(Map.of("error","Войдите под учётной записью с нужными правами"));
        String message="Проверьте введённые данные";
        if(e instanceof IllegalArgumentException) message=e.getMessage();
        else if(e instanceof NoSuchElementException || e instanceof EmptyResultDataAccessException) message="Запись не найдена";
        else if(e instanceof DataAccessException) message="Не удалось сохранить данные. Обновите страницу и повторите попытку";
        else if(!(e instanceof org.springframework.http.converter.HttpMessageNotReadableException)) {
            e.printStackTrace();
            return ResponseEntity.internalServerError().body(Map.of("error","Ошибка сервера. Повторите попытку"));
        }
        return ResponseEntity.badRequest().body(Map.of("error",message));
    }
}
