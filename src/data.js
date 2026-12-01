export const seedProducts = [
  {id:'demo-1',code:'PLA-STD-12',name:'Placa de yeso estándar',category:'Placas',brand:'Durlock',measure:'1,20 × 2,40 m · 12,5 mm',unit:'unidad',supplier:'Distribuidora Centro',cost:10500,price:15500,min_stock:25,stock:86},
  {id:'demo-2',code:'PER-M70-260',name:'Montante galvanizado 70 mm',category:'Perfiles',brand:'Barbieri',measure:'2,60 m',unit:'tira',supplier:'Aceros Córdoba',cost:3700,price:5600,min_stock:40,stock:18},
  {id:'demo-3',code:'TOR-T1-1000',name:'Tornillo T1 punta aguja',category:'Fijaciones',brand:'Tornillos del Sur',measure:'Caja × 1.000',unit:'caja',supplier:'Distribuidora Centro',cost:6900,price:10500,min_stock:12,stock:32},
  {id:'demo-4',code:'MAS-LPU-32',name:'Masilla lista para usar',category:'Masillas',brand:'Durlock',measure:'Balde 32 kg',unit:'balde',supplier:'Materiales Norte',cost:26500,price:38900,min_stock:10,stock:7},
  {id:'demo-5',code:'CIN-PAP-50',name:'Cinta de papel microperforada',category:'Accesorios',brand:'Knauf',measure:'Rollo 50 m',unit:'rollo',supplier:'Materiales Norte',cost:3450,price:5200,min_stock:15,stock:44},
  {id:'demo-6',code:'PER-S70-260',name:'Solera galvanizada 70 mm',category:'Perfiles',brand:'Barbieri',measure:'2,60 m',unit:'tira',supplier:'Aceros Córdoba',cost:3500,price:5300,min_stock:35,stock:63}
];
export const formatMoney = value => new Intl.NumberFormat('es-AR',{style:'currency',currency:'ARS',maximumFractionDigits:2}).format(Number(value)||0);
export const formatDate = value => new Intl.DateTimeFormat('es-AR',{dateStyle:'short',timeStyle:'short',timeZone:'America/Argentina/Cordoba'}).format(new Date(value));
export function applyMovement(stock,type,quantity){
  const n=Number(quantity);
  if(!Number.isInteger(n)||n<=0)throw new Error('La cantidad debe ser un entero positivo.');
  if(!['ingreso','devolucion','ajuste_salida','ajuste_entrada'].includes(type))throw new Error('Tipo de movimiento inválido.');
  const next=Number(stock)+(type==='ingreso'||type==='devolucion'||type==='ajuste_entrada'?n:-n);
  if(next<0)throw new Error('No hay stock suficiente para este movimiento.');
  return next;
}
