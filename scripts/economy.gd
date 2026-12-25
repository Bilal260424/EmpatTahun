extends RefCounted
class_name StudentEconomy

# Fictional prototype prices and balancing; all currency is integer rupiah.
const FOOD:Dictionary={
	"rice":{"name":"Nasi putih","price":3000,"food":17,"water":0},
	"egg":{"name":"Telur balado","price":4000,"food":16,"water":0},
	"chicken":{"name":"Ayam goreng","price":9000,"food":31,"water":0},
	"tempe":{"name":"Tempe orek","price":2000,"food":11,"water":0},
	"vegetable":{"name":"Sayur tumis","price":2000,"food":9,"water":3},
	"tea":{"name":"Es teh","price":3000,"food":0,"water":25},
	"glass_water":{"name":"Air putih","price":2000,"food":0,"water":35},
}
const GOODS:Dictionary={
	"water":{"name":"Air mineral","price":4000,"food":0,"water":42,"kind":"consume"},
	"bread":{"name":"Roti","price":5000,"food":22,"water":0,"kind":"consume"},
	"milk":{"name":"Susu kotak","price":7000,"food":12,"water":26,"kind":"consume"},
	"biscuit":{"name":"Biskuit","price":6000,"food":18,"water":0,"kind":"consume"},
	"ricepack":{"name":"Nasi kepal","price":9000,"food":32,"water":0,"kind":"consume"},
	"juice":{"name":"Jus buah kemasan","price":8000,"food":10,"water":30,"kind":"consume"},
	"fruitpack":{"name":"Potongan buah","price":8000,"food":16,"water":18,"kind":"consume"},
	"poster":{"name":"Poster kamar","price":12000,"kind":"decor"},
	"rug":{"name":"Karpet kecil","price":18000,"kind":"decor"},
	"lamp":{"name":"Lampu meja","price":45000,"kind":"decor"},
	"fan":{"name":"Kipas meja","price":85000,"kind":"decor"},
	"clock":{"name":"Jam dinding","price":35000,"kind":"decor"},
}
const MADURA:Array[String]=["water","bread","milk","biscuit","poster","rug"]
const GROCERIES:Array[String]=["water","bread","milk","biscuit","ricepack","juice","fruitpack"]
const ELECTRONICS:Array[String]=["lamp","fan","clock"]
const DECOR:Array[String]=["poster","rug","lamp","fan","clock"]

static func total(cart:Dictionary,catalog:Dictionary)->Dictionary:
	var result:Dictionary={"price":0,"food":0,"water":0,"count":0}
	for id in cart:
		if not catalog.has(id):continue
		var qty:int=clampi(int(cart[id]),0,5)
		var entry:Dictionary=catalog[id]
		result["price"]+=int(entry["price"])*qty
		result["food"]+=int(entry.get("food",0))*qty
		result["water"]+=int(entry.get("water",0))*qty
		result["count"]+=qty
	return result
