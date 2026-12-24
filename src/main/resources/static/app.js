const $=s=>document.querySelector(s), main=$('main'), modal=$('dialog')
const esc=v=>String(v??'').replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;').replaceAll("'","&#39;")
const money=v=>Number(v).toLocaleString('ru-RU',{maximumFractionDigits:2})+' ₽'
const date=v=>new Date(v).toLocaleString('ru-RU',{dateStyle:'short',timeStyle:'short'})
const photos=['Маргарита','Пепперони','Бургер','Паста Карбонара','Цезарь','Кофе','Лимонад','Кола','Вода','Картофель фри','Чизкейк']
const options=(list,id,name,selected)=>list.map(x=>`<option value="${x[id]}" ${x[id]==selected?'selected':''}>${esc(x[name])}</option>`).join('')
let data,user,admin,client,manager,page,query='',category=0,sort='',timer

function tell(message,error=false){
    if(modal.open){$('.err').textContent=message;return}
    const toast=$('#toast')
    clearTimeout(timer)
    toast.textContent=message
    toast.className=error?'error':''
    toast.hidden=false
    timer=setTimeout(()=>toast.hidden=true,3600)
}
async function request(path,body){
    const res=await fetch('/api/'+path,body?{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)}:{cache:'no-store'})
    const text=await res.text()
    const result=text?JSON.parse(text):null
    if(!res.ok)throw Error(result?.error||'Ошибка запроса')
    return result
}
async function act(path,body,message,target){
    try{
        const result=await request(path,body)
        modal.close()
        if(target && location.hash!=='#'+target)location.hash=target
        else await refresh()
        if(message) tell(path==='checkout'?'Оформлен заказ № '+result:message)
    }catch(error){tell(error.message,true)}
}
function popup(title,fields,button,submit){
    $('dialog section').innerHTML=`<h2>${title}</h2><form>${fields}<div class="err" role="alert"></div><button>${button}</button></form>`
    $('dialog form').onsubmit=async e=>{
        e.preventDefault()
        const form=e.target,b=form.querySelector('button:last-child')
        b.disabled=true
        try{await submit(Object.fromEntries(new FormData(form)))}finally{b.disabled=false}
    }
    if(!modal.open) modal.showModal()
    else $('dialog input')?.focus()
}
function login(target='menu'){
    popup('Вход в Tavola',`
    <label>Электронная почта<input type="email" name="email" required autocomplete="username"></label>
    <label>Пароль<input type="password" name="password" required autocomplete="current-password"></label>
    <label>Демо-аккаунт<select onchange="this.form.email.value=this.value;this.form.password.value=this.value?'Demo123!':''">
    <option value="">Выберите роль для проверки</option><option value="ivan@mail.com">Клиент</option><option value="admin@restaurant.com">Администратор</option>
    <option value="manager@restaurant.com">Менеджер</option><option value="petr@restaurant.com">Официант</option></select></label>`,'Войти',x=>act('login',x,'Вход выполнен',target))
    switchForm('Создать аккаунт',()=>register(target))
}
function switchForm(label,open){
    const button=document.createElement('button')
    button.className='quiet'
    button.type='button'
    button.textContent=label
    button.onclick=open
    $('dialog form').after(button)
}
function register(target='menu'){
    popup('Регистрация',`
    <label>Имя<input name="name" required maxlength="200" autocomplete="name"></label>
    <label>Электронная почта<input type="email" name="email" required maxlength="200" autocomplete="email"></label>
    <label>Пароль<input type="password" name="password" required minlength="8" placeholder="Не менее 8 символов" autocomplete="new-password"></label>
    <label>Повторите пароль<input type="password" name="confirmation" required autocomplete="new-password"></label>`,
    'Зарегистрироваться',x=>{
        if(x.password!==x.confirmation)return tell('Пароли не совпадают',true)
        return act('register',x,'Аккаунт создан. Вы вошли как клиент',target)
    })
    switchForm('Уже есть аккаунт? Войти',()=>login(target))
}
async function refresh(){
    try{
        data=await request('state')
        user=data.user
        admin=user?.role==='Администратор'
        client=user?.role==='Клиент'
        manager=admin||user?.role==='Менеджер'
        page=location.hash.slice(1)||'menu'
        const links={menu:'Меню'}
        if(user) Object.assign(links,{orders:client?'Мои заказы':'Заказы',booking:'Бронирования'})
        if(admin)links.database='База данных'
        if(!Object.hasOwn(links,page)&&!(page==='cart'&&client))page='menu'
        $('nav').innerHTML=Object.entries(links).map(([k,v])=>`<a href="#${k}" class="${k===page?'active':''}">${v}</a>`).join('')
        $('#account').innerHTML=user?`<div>${esc(user.name)}<br><small>${user.role}</small></div>
        ${client?`<a class="primary" href="#cart">Корзина · ${Object.values(data.cart).reduce((a,b)=>a+b,0)}</a>`:''}
        <button class="quiet" onclick="act('logout',{},'Вы вышли','menu')">Выйти</button>`:`<button onclick="login()">Войти</button>`
        ;({menu,cart,orders,booking,database})[page]()
    }catch(error){tell('Не удалось загрузить данные. Обновите страницу. '+error.message,true);console.error(error)}
}
function menu(){
    main.innerHTML=`${user?'':`<div class="hero"><div class="over">Tavola &nbsp; / &nbsp; Ресторан</div><h1>Италия<br>за вашим столом</h1><button onclick="login('booking')">Забронировать столик</button></div>`}
    <div class="tools"><h1>Меню</h1><div class="actions">
    <input type="search" aria-label="Поиск" placeholder="Найти блюдо…" value="${esc(query)}" oninput="query=this.value;cards()">
    <select aria-label="Сортировка" id="sort" onchange="sort=this.value;cards()"><option value="">По названию</option><option value="asc">Сначала дешевле</option><option value="desc">Сначала дороже</option></select>
    ${admin?'<button onclick="edit()">+ Добавить блюдо</button>':''}</div></div>
    <div class="pills">${[{categoryid:0,categoryname:'Все блюда'},...data.categories].map(c=>`<button class="${category===c.categoryid?'active':''}" onclick="category=${c.categoryid};menu()">${esc(c.categoryname)}</button>`).join('')}</div>
    <div class="grid"></div>`
    $('#sort').value=sort
    cards()
}
function step(id,n){
    return `<div class="step"><button aria-label="Уменьшить" onclick="add(${id},-1)">−</button>${n}<button aria-label="Увеличить" onclick="add(${id},1)">+</button></div>`
}
function add(dish,delta){return act('cart',{dish,delta},delta>0?'Добавлено в корзину':'Количество изменено')}
function cards(){
    const list=data.dishes.filter(d=>(!category||d.category===category)&&d.name.toLowerCase().includes(query.trim().toLowerCase()))
    if(sort)list.sort((a,b)=>(a.price-b.price)*(sort==='asc'?1:-1))
    $('.grid').innerHTML=list.map(d=>{
        const img=photos.indexOf(d.name)+1
        const action=admin?`<button onclick="edit(${d.id})">Изменить</button>`:!user?'<button onclick="login()">+ В корзину</button>':!client?'':data.cart[d.id]?step(d.id,data.cart[d.id]):`<button onclick="add(${d.id},1)">+ В корзину</button>`
        return `<article class="box food">${img?`<img src="${img}.jpg" alt="${esc(d.name)}">`:'<div class="placeholder-img">Tavola</div>'}
        <section><h3>${esc(d.name)}</h3><p>${esc(d.description)}</p>${d.available?'':'<p class="err">Снято с продажи</p>'}
        <div class="line"><strong>${money(d.price)}</strong>${action}</div></section></article>`
    }).join('')||'<p>Блюд не найдено. Измените запрос или категорию.</p>'
}
function edit(id){
    const d=data.dishes.find(x=>x.id===id)||{available:true}
    popup(id?'Изменить блюдо':'Новое блюдо',`
    <label>Название<input name="name" required maxlength="150" value="${esc(d.name)}"></label>
    <label>Категория<select name="category">${options(data.categories,'categoryid','categoryname',d.category)}</select></label>
    <label>Цена, ₽<input name="price" type="number" step=".01" required value="${d.price??''}"></label>
    <label>Описание<textarea name="description" maxlength="500">${esc(d.description)}</textarea></label>
    <div><input id="av" type="checkbox" name="available" ${d.available?'checked':''}> Доступно для заказа</div>`,'Сохранить',x=>{
        if(!x.available&&d.available&&!confirm('Скрыть блюдо из меню клиентов?'))return
        query='';category=0
        return act('dishes',{...x,id,price:Number(x.price),category:+x.category,available:!!x.available},'Меню обновлено')
    })
}
function tables(free){
    return data.tables.filter(t=>!free||t.tablestatus==='Свободен').map(t=>`<option value="${t.tableid}">№ ${t.tablenumber} · мест — ${t.seats}</option>`).join('')
}
function cart(){
    let total=0
    const lines=Object.entries(data.cart).map(([id,n])=>{
        const d=data.dishes.find(x=>x.id==id)
        total+=(d?.price||0)*n
        return `<div class="box line"><div><h3>${esc(d?.name||'Блюдо недоступно')}</h3>${money(d?.price||0)} за порцию</div>${step(id,n)}<strong>${money((d?.price||0)*n)}</strong><button class="quiet" onclick="add(${id},-${n})">Удалить</button></div>`
    }).join('')
    main.innerHTML=`<div class="tools"><h1>Корзина</h1><a href="#menu">← Вернуться в меню</a></div>
    ${!lines?'<div class="box">В корзине пока пусто</div>':`<div class="split"><div class="stack">${lines}</div>
    <div class="box"><div class="line"><h3>Итого</h3><strong>${money(total)}</strong></div>
    <form><label>Свободный столик<select name="table" required>${tables(true)||'<option value="">Свободных мест нет</option>'}</select></label>
    <label>Оплата в ресторане<select name="method"><option>Карта</option><option>Наличные</option></select></label><button>Оформить заказ</button></form></div></div>`}`
    if(lines)$('main form').onsubmit=e=>{
        e.preventDefault()
        if(confirm('Оформить заказ на '+money(total)+'?'))act('checkout',{table:+e.target.table.value,method:e.target.elements.namedItem('method').value},true,'orders')
    }
}
function badge(value){return `<span class="badge ${['Новый','Отменён','Отменена','Ожидает подтверждения'].includes(value)?'warn':''}">${esc(value)}</span>`}
function orders(){
    const next={'Новый':'Готовится','Готовится':'Подан','Подан':'Оплачен'}
    main.innerHTML=`<div class="tools"><h1>${client?'Мои заказы':'Заказы'}</h1><button class="soft" onclick="refresh()">Обновить</button></div><div class="stack">`+data.orders.map(o=>{
        const id=o.orderid
        const action=next[o.orderstatus]
        const items=data.items.filter(i=>i.orderid===id).map(i=>esc(i.dishname)+' × '+i.quantity+' · '+money(i.unitprice*i.quantity)).join(' &nbsp; / &nbsp; ')
        return `<div class="box"><div class="line"><h3>№ ${id} &nbsp; · &nbsp; Столик ${o.tablenumber}</h3>${badge(o.orderstatus)}</div>
        <p>${date(o.createdat)} · ${esc(o.fullname)} · Официант — ${esc(o.waiter)}</p>${items}
        <hr><div class="line"><div><strong>${money(o.amount)}</strong> · ${esc(o.paymentmethod)} · ${esc(o.paymentstatus)}</div>
        ${action&&(manager||user.id===o.waiterid)?`<div class="actions">
        ${manager?`<select aria-label="Официант" id="w${id}">${options(data.waiters,'userid','fullname',o.waiterid)}</select>`:''}
        <button onclick="changeOrder(${id},'${action}')">→ ${action}</button>
        ${manager&&o.orderstatus!=='Подан'?`<button class="soft" onclick="changeOrder(${id},'Отменён')">Отменить</button>`:''}</div>`:''}</div></div>`
    }).join('')+'</div>'
    if(!data.orders.length)$('.stack').textContent='Заказов пока нет'
}
function changeOrder(id,status){
    if(confirm('Перевести заказ № '+id+' в статус «'+status+'»?'))act('orders',{id,status,waiter:manager?+$('#w'+id).value:user.id},'Заказ обновлён')
}
function booking(){
    main.innerHTML=`<div class="tools"><h1>Бронирования</h1><button onclick="refresh()" class="soft">Обновить</button></div>
    <div class="grid">${data.tables.map(t=>`<div class="box"><h3>Столик ${t.tablenumber}</h3>Мест — ${t.seats} · ${badge(t.tablestatus)}</div>`).join('')}</div>
    <div class="tools"><h2>${client?'Мои заявки':'Заявки'}</h2>${client?'<button onclick="reserve()">Забронировать столик</button>':''}</div>
    <div class="stack">${data.bookings.map(b=>`<div class="box"><div class="line"><h3>Столик ${b.tablenumber} · ${date(b.reservationdate)}</h3>${badge(b.reservationstatus)}</div>
    <p>${esc(b.fullname)} · Гостей — ${b.guestcount} · ${esc(b.note)}</p>
    ${manager&&b.reservationstatus==='Ожидает подтверждения'?`<div class="actions"><button onclick="decide(${b.reservationid},'Подтверждена')">Подтвердить</button>
    <button class="soft" onclick="decide(${b.reservationid},'Отменена')">Отменить</button></div>`:''}</div>`).join('')||'Пока нет заявок'}</div>`
}
function decide(id,status){
    if(confirm('Изменить статус брони на «'+status+'»?'))act('reservations',{id,status},'Статус изменён')
}
function reserve(){
    popup('Новая бронь',`<label>Столик<select name="table">${tables(false)}</select></label>
    <label>Дата и время на 2 часа<input type="datetime-local" name="date" required></label>
    <label>Количество гостей<input type="number" min="1" value="2" name="guests" required></label>
    <label>Комментарий<textarea name="note" maxlength="500"></textarea></label>`,'Отправить заявку',x=>act('book',{...x,table:+x.table,guests:+x.guests},'Заявка отправлена'))
}
function database(){
    main.innerHTML=`<div class="tools"><h1>База данных</h1><button onclick="refresh()">Обновить</button></div><div class="box">
    <div class="line"><h3>${esc(data.database)}</h3>${badge('Подключено')}</div><hr>
    <table class="table"><thead><tr><th>Таблица</th><th>Записей</th></tr></thead><tbody>${Object.entries(data.counts).map(([k,v])=>`<tr><td>${k}</td><td>${v}</td></tr>`).join('')}</tbody></table></div>`
}
window.onhashchange=()=>{modal.close();scrollTo(0,0);refresh()}
refresh()
