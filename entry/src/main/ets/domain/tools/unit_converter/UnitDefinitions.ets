import { UnitCategory, UnitDefinition } from '../../core/Models';

const SI_SOURCE = 'SI Brochure and NIST unit conversion factors';
const ENGINEERING_SOURCE = 'Engineering unit conversion handbook';

function unit(symbol: string, name: string, factorToSI: number, precision: number, allowNegative: boolean = false): UnitDefinition {
  return { symbol, name, factorToSI, offsetToSI: 0, allowNegative, precision };
}

export const UNIT_CATEGORIES: UnitCategory[] = [
  {
    id: 'length', name: '长度', source: ENGINEERING_SOURCE, sourceStatus: 'partial', defaultFrom: 'm', defaultTo: 'mm',
    units: [unit('m', '米', 1, 3), unit('mm', '毫米', 0.001, 1), unit('cm', '厘米', 0.01, 2), unit('km', '千米', 1000, 4), unit('in', '英寸', 0.0254, 3), unit('ft', '英尺', 0.3048, 3), unit('mil', '密耳', 0.0000254, 1)]
  },
  {
    id: 'area', name: '面积', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'm2', defaultTo: 'cm2',
    units: [unit('m2', '平方米', 1, 4), unit('cm2', '平方厘米', 0.0001, 2), unit('mm2', '平方毫米', 0.000001, 1), unit('km2', '平方千米', 1000000, 6), unit('in2', '平方英寸', 0.00064516, 4), unit('ft2', '平方英尺', 0.09290304, 4)]
  },
  {
    id: 'volume', name: '体积', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'm3', defaultTo: 'L',
    units: [unit('m3', '立方米', 1, 4), unit('L', '升', 0.001, 3), unit('mL', '毫升', 0.000001, 1), unit('US gal', '美制加仑', 0.003785411784, 4), unit('ft3', '立方英尺', 0.028316846592, 4), unit('bbl', '石油桶', 0.158987294928, 4)]
  },
  {
    id: 'mass', name: '质量', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'kg', defaultTo: 'g',
    units: [unit('kg', '千克', 1, 3), unit('g', '克', 0.001, 1), unit('t', '吨', 1000, 4), unit('lb', '磅', 0.45359237, 3), unit('oz', '盎司', 0.028349523125, 3)]
  },
  {
    id: 'mass-flow', name: '质量流量', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'kg/h', defaultTo: 't/h',
    units: [unit('kg/s', '千克每秒', 1, 4), unit('kg/h', '千克每小时', 1 / 3600, 3), unit('t/h', '吨每小时', 1000 / 3600, 4), unit('lb/h', '磅每小时', 0.45359237 / 3600, 3)]
  },
  {
    id: 'flow', name: '实际体积流量', source: ENGINEERING_SOURCE, sourceStatus: 'partial', defaultFrom: 'm3/h', defaultTo: 'L/s',
    units: [unit('m3/s', '立方米每秒', 1, 6), unit('m3/h', '立方米每小时', 1 / 3600, 3), unit('L/s', '升每秒', 0.001, 3), unit('L/min', '升每分钟', 0.001 / 60, 2), unit('US gpm', '美制加仑每分钟', 0.003785411784 / 60, 3)]
  },
  {
    id: 'normal-flow', name: '标准体积流量', source: ENGINEERING_SOURCE, sourceStatus: 'partial', defaultFrom: 'Nm3/h', defaultTo: 'NL/min',
    units: [unit('Nm3/s', '标准立方米每秒', 1, 6), unit('Nm3/h', '标准立方米每小时', 1 / 3600, 3), unit('NL/min', '标准升每分钟', 0.001 / 60, 2)]
  },
  {
    id: 'velocity', name: '速度', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'm/s', defaultTo: 'km/h',
    units: [
      unit('m/s', '米每秒', 1, 3),
      unit('cm/s', '厘米每秒', 0.01, 3),
      unit('m/min', '米每分钟', 1 / 60, 3),
      unit('km/h', '公里每小时', 1 / 3.6, 2),
      unit('ft/s', '英尺每秒', 0.3048, 3),
      unit('ft/min', '英尺每分钟', 0.00508, 3),
      unit('mph', '英里每小时', 0.44704, 3)
    ]
  },
  {
    id: 'pressure', name: '压力', source: ENGINEERING_SOURCE, sourceStatus: 'partial', defaultFrom: 'MPa', defaultTo: 'kPa',
    units: [unit('Pa', '帕', 1, 0), unit('kPa', '千帕', 1000, 2), unit('MPa', '兆帕', 1000000, 4), unit('bar', '巴', 100000, 3), unit('atm', '标准大气压', 101325, 4), unit('psi', '磅力每平方英寸', 6894.757293168, 2), unit('mmH2O', '毫米水柱', 9.80665, 1), unit('mH2O', '米水柱', 9806.65, 2), unit('mmHg', '毫米汞柱', 133.322387415, 1), unit('kgf/cm2', '公斤力每平方厘米', 98066.5, 3)]
  },
  {
    id: 'temperature', name: '温度', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'degC', defaultTo: 'K',
    units: [unit('K', '开尔文', 1, 2), { symbol: 'degC', name: '摄氏度', factorToSI: 1, offsetToSI: 273.15, allowNegative: true, precision: 2 }, { symbol: 'degF', name: '华氏度', factorToSI: 5 / 9, offsetToSI: 459.67, allowNegative: true, precision: 2 }]
  },
  {
    id: 'temperature-difference', name: '温差', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'degC', defaultTo: 'degF',
    units: [unit('K', '开尔文温差', 1, 2, true), unit('degC', '摄氏温差', 1, 2, true), unit('degF', '华氏温差', 5 / 9, 2, true)]
  },
  {
    id: 'density', name: '密度', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'kg/m3', defaultTo: 'g/cm3',
    units: [unit('kg/m3', '千克每立方米', 1, 2), unit('g/cm3', '克每立方厘米', 1000, 4), unit('kg/L', '千克每升', 1000, 4), unit('g/L', '克每升', 1, 2), unit('lb/ft3', '磅每立方英尺', 16.01846337396, 2)]
  },
  {
    id: 'dynamic-viscosity', name: '动力黏度', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'mPa.s', defaultTo: 'Pa.s',
    units: [unit('Pa.s', '帕秒', 1, 6), unit('mPa.s', '毫帕秒', 0.001, 3), unit('cP', '厘泊', 0.001, 3)]
  },
  {
    id: 'kinematic-viscosity', name: '运动黏度', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'mm2/s', defaultTo: 'm2/s',
    units: [unit('m2/s', '平方米每秒', 1, 8), unit('mm2/s', '平方毫米每秒', 0.000001, 3), unit('cSt', '厘斯', 0.000001, 3)]
  },
  {
    id: 'thermal-conductivity', name: '导热系数', source: ENGINEERING_SOURCE, sourceStatus: 'partial', defaultFrom: 'W/(m.K)', defaultTo: 'kcal/(m.h.degC)',
    units: [unit('W/(m.K)', '瓦每米开尔文', 1, 4), unit('kcal/(m.h.degC)', '千卡每米时摄氏度', 1.163, 4), unit('Btu/(h.ft.degF)', '英热单位每小时英尺华氏度', 1.730735, 4)]
  },
  {
    id: 'heat-transfer-coefficient', name: '传热系数', source: ENGINEERING_SOURCE, sourceStatus: 'partial', defaultFrom: 'W/(m2.K)', defaultTo: 'kcal/(m2.h.degC)',
    units: [unit('W/(m2.K)', '瓦每平方米开尔文', 1, 3), unit('kW/(m2.K)', '千瓦每平方米开尔文', 1000, 4), unit('kcal/(m2.h.degC)', '千卡每平方米时摄氏度', 1.163, 3), unit('Btu/(h.ft2.degF)', '英热单位每小时平方英尺华氏度', 5.678263, 3)]
  },
  {
    id: 'power', name: '功率', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'kW', defaultTo: 'W',
    units: [unit('W', '瓦', 1, 1), unit('kW', '千瓦', 1000, 3), unit('hp', '机械马力', 745.699871582, 3), unit('kcal/h', '千卡每小时', 1.163, 3)]
  },
  {
    id: 'energy', name: '能量和热量', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'kJ', defaultTo: 'kcal',
    units: [unit('J', '焦耳', 1, 0), unit('kJ', '千焦', 1000, 3), unit('MJ', '兆焦', 1000000, 4), unit('kWh', '千瓦时', 3600000, 4), unit('cal', '卡', 4.184, 2), unit('kcal', '千卡', 4184, 3), unit('Btu(IT)', '英热单位', 1055.05585262, 3)]
  },
  {
    id: 'force', name: '力', source: SI_SOURCE, sourceStatus: 'verified', defaultFrom: 'N', defaultTo: 'kN',
    units: [unit('N', '牛顿', 1, 2), unit('kN', '千牛', 1000, 4), unit('kgf', '公斤力', 9.80665, 3), unit('lbf', '磅力', 4.4482216152605, 3)]
  }
];

export function getUnitCategories(): UnitCategory[] {
  return UNIT_CATEGORIES;
}

export function findCategory(categoryId: string): UnitCategory | undefined {
  return UNIT_CATEGORIES.find((category: UnitCategory) => category.id === categoryId);
}

export function getUnits(categoryId: string): UnitDefinition[] {
  const category = findCategory(categoryId);
  return category ? category.units : [];
}

export function findUnit(categoryId: string, symbol: string): UnitDefinition | undefined {
  return getUnits(categoryId).find((unitDefinition: UnitDefinition) => unitDefinition.symbol === symbol);
}
