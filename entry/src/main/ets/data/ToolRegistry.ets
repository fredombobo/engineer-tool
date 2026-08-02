import { ToolMeta, ToolModule } from '../domain/core/Models';

function tool(id: string, name: string, moduleId: string, moduleName: string, implemented: boolean = false): ToolMeta {
  return {
    id,
    name,
    moduleId,
    moduleName,
    description: implemented ? '已接入 ArkTS/ArkUI，可在手机端试用' : '已迁移源码，待接入手机端 UI 复测',
    status: implemented ? 'implemented' : 'pending'
  };
}

export const TOOL_MODULES: ToolModule[] = [
  {
    id: 'basic',
    name: '基础与数据',
    color: '#A51482',
    tools: [
      tool('unit-converter', '单位换算', 'basic', '基础与数据', true),
      tool('concentration-converter', '浓度换算', 'basic', '基础与数据', true),
      tool('media-property-query', '介质属性查询', 'basic', '基础与数据', true),
      tool('pipe-spec-lookup', '管道规格速查', 'basic', '基础与数据', true),
      tool('gas-density', '气体密度计算', 'basic', '基础与数据', true),
      tool('solution-preparation', '溶液配制计算', 'basic', '基础与数据', true),
      tool('ph-calculator', 'pH 计算', 'basic', '基础与数据', true)
    ]
  },
  {
    id: 'fluid',
    name: '流体输送',
    color: '#0277BD',
    tools: [
      tool('pipe-diameter-calculation', '管径计算', 'fluid', '流体输送', true),
      tool('standard-dn-recommend', '标准管径推荐', 'fluid', '流体输送', true),
      tool('reynolds-number', '雷诺数计算', 'fluid', '流体输送', true),
      tool('velocity-reference', '流速推荐值', 'fluid', '流体输送', true),
      tool('pipe-pressure-drop', '管道压降计算', 'fluid', '流体输送', true),
      tool('gas-reducer-pressure-drop', '气体大小头压降', 'fluid', '流体输送', true),
      tool('fitting-resistance', '管件局部阻力', 'fluid', '流体输送', true),
      tool('gravity-flow', '重力流计算', 'fluid', '流体输送', true),
      tool('hydraulic-gradient', '水力坡度计算', 'fluid', '流体输送', true),
      tool('pipe-wall-thickness', '管道壁厚计算', 'fluid', '流体输送', true),
      tool('pipe-thermal-expansion', '管道热膨胀', 'fluid', '流体输送', true),
      tool('pipe-series-parallel', '串并联管道', 'fluid', '流体输送', true),
      tool('water-hammer', '水锤压力计算', 'fluid', '流体输送', true),
      tool('compressed-air-receiver', '压缩空气储气与泄漏', 'fluid', '流体输送', true)
    ]
  },
  {
    id: 'pump',
    name: '泵与风机',
    color: '#8B0A6E',
    tools: [
      tool('pump-power', '泵功率选择', 'pump', '泵与风机', true),
      tool('pump-head', '泵扬程计算', 'pump', '泵与风机', true),
      tool('head-pressure', '扬程压力换算', 'pump', '泵与风机', true),
      tool('npsha', 'NPSHa 汽蚀余量', 'pump', '泵与风机', true),
      tool('pump-affinity', '泵相似定律', 'pump', '泵与风机', true),
      tool('fan-power', '风机功率', 'pump', '泵与风机', true),
      tool('npsh-margin', '汽蚀余量校核', 'pump', '泵与风机', true),
      tool('pump-system-curve', '泵系统曲线交点', 'pump', '泵与风机', true)
    ]
  },
  {
    id: 'electrical',
    name: '电气计算',
    color: '#5A6B35',
    tools: [
      tool('three-phase-power', '三相电功率', 'electrical', '电气计算', true)
    ]
  },
  {
    id: 'tank',
    name: '容器与储罐',
    color: '#004D40',
    tools: [
      tool('vertical-tank', '立罐体积计算', 'tank', '容器与储罐', true),
      tool('horizontal-tank', '卧罐液位体积', 'tank', '容器与储罐', true),
      tool('spherical-tank', '球罐体积', 'tank', '容器与储罐', true),
      tool('rectangular-tank', '矩形容器', 'tank', '容器与储罐', true),
      tool('tank-wall-thickness', '储罐壁厚', 'tank', '容器与储罐', true)
    ]
  },
  {
    id: 'valve',
    name: '阀门与调节',
    color: '#901070',
    tools: [
      tool('control-valve-cv', '调节阀 Cv 计算', 'valve', '阀门与调节', true),
      tool('choked-flow', '气体阻塞流判断', 'valve', '阀门与调节', true),
      tool('orifice-meter', '孔板流量计算', 'valve', '阀门与调节', true),
      tool('safety-valve-relief', '安全阀泄放面积', 'valve', '阀门与调节', true),
      tool('prv-sizing', '减压调节阀 Cv', 'valve', '阀门与调节', true)
    ]
  },
  {
    id: 'heat',
    name: '传热计算',
    color: '#E65100',
    tools: [
      tool('humid-air-properties', '湿空气性质', 'heat', '传热计算', true),
      tool('heat-conduction', '热传导', 'heat', '传热计算', true),
      tool('convection-ht', '对流换热', 'heat', '传热计算', true),
      tool('exchanger-area', '换热器面积', 'heat', '传热计算', true),
      tool('lmtd-calc', 'LMTD 计算', 'heat', '传热计算', true),
      tool('ntu-effectiveness', 'NTU 有效度', 'heat', '传热计算', true),
      tool('insulation-thickness', '保温层厚度', 'heat', '传热计算', true),
      tool('ht-coefficient-lookup', '传热系数查询', 'heat', '传热计算', true),
      tool('fin-tube-ht', '翅片管换热', 'heat', '传热计算', true),
      tool('heat-loss', '热损失计算', 'heat', '传热计算', true),
      tool('lmtd-correction', '温差修正系数', 'heat', '传热计算', true),
      tool('radiation-ht', '辐射换热', 'heat', '传热计算', true)
    ]
  },
  {
    id: 'steam',
    name: '蒸汽系统',
    color: '#455A64',
    tools: [
      tool('saturated-steam', '饱和蒸汽性质', 'steam', '蒸汽系统', true),
      tool('superheated-steam', '过热蒸汽性质', 'steam', '蒸汽系统', true),
      tool('steam-consumption', '蒸汽耗量', 'steam', '蒸汽系统', true),
      tool('condensate-load', '冷凝水量', 'steam', '蒸汽系统', true)
    ]
  }
];

export function getAllTools(): ToolMeta[] {
  const result: ToolMeta[] = [];
  TOOL_MODULES.forEach((module: ToolModule) => {
    module.tools.forEach((item: ToolMeta) => result.push(item));
  });
  return result;
}

export function findToolById(toolId: string): ToolMeta | undefined {
  return getAllTools().find((item: ToolMeta) => item.id === toolId);
}

export function getImplementedTools(): ToolMeta[] {
  return getAllTools().filter((item: ToolMeta) => item.status === 'implemented');
}
