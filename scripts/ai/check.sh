#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

required_files=(
  "AGENTS.md"
  "docs/harness/PROJECT_BRIEF.md"
  "AppScope/app.json5"
  "entry/src/main/module.json5"
  "entry/src/main/ets/pages/Index.ets"
  "entry/src/main/ets/domain/tools/unit_converter/UnitConverter.ets"
  "entry/src/main/ets/ui/pages/AppShell.ets"
)

for file in "${required_files[@]}"; do
  if [[ ! -f "$file" ]]; then
    echo "missing required file: $file" >&2
    exit 1
  fi
done

RG_PATH="$(command -v rg 2>/dev/null || true)"
if [[ -n "$RG_PATH" && -x "$RG_PATH" ]]; then
  if "$RG_PATH" -n "C:\\\\Users\\\\13818\\\\\\.codex|CodeBuddy|wx\\.cloud|cloudbase" entry/src/main/ets AppScope entry/src/main/module.json5; then
    echo "production code contains forbidden reference or cloud API" >&2
    exit 1
  fi
else
  if grep -R -n -E "C:\\\\Users\\\\13818\\\\\\.codex|CodeBuddy|wx\\.cloud|cloudbase" entry/src/main/ets AppScope entry/src/main/module.json5; then
    echo "production code contains forbidden reference or cloud API" >&2
    exit 1
  fi
fi

echo "static checks passed"

run_tool_coverage_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_tool_coverage.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_tool_coverage.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_tool_coverage.ps1"
    return
  fi

  echo "tool coverage audit skipped: PowerShell not found"
}

run_tool_coverage_audit

run_destructive_action_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_destructive_actions.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_destructive_actions.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_destructive_actions.ps1"
    return
  fi

  echo "destructive action audit skipped: PowerShell not found"
}

run_destructive_action_audit

run_legal_document_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_legal_documents.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_legal_documents.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_legal_documents.ps1"
    return
  fi

  echo "legal document audit skipped: PowerShell not found"
}

run_legal_document_audit

run_appgallery_review_fix_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_appgallery_review_fixes.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_appgallery_review_fixes.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_appgallery_review_fixes.ps1"
    return
  fi

  echo "AppGallery review fix audit skipped: PowerShell not found"
}

run_appgallery_review_fix_audit

run_profile_schema_version_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_profile_schema_version.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_profile_schema_version.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_profile_schema_version.ps1"
    return
  fi

  echo "Profile schema-version audit skipped: PowerShell not found"
}

run_profile_schema_version_audit

run_numeric_input_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_numeric_input_controls.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_numeric_input_controls.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_numeric_input_controls.ps1"
    return
  fi

  echo "numeric input audit skipped: PowerShell not found"
}

run_numeric_input_audit

run_unit_converter_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_unit_converter_contract.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_unit_converter_contract.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_unit_converter_contract.ps1"
    return
  fi

  echo "unit converter contract audit skipped: PowerShell not found"
}

run_unit_converter_contract_audit

run_pipe_diameter_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_pipe_diameter_contract.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pipe_diameter_contract.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pipe_diameter_contract.ps1"
    return
  fi

  echo "pipe diameter contract audit skipped: PowerShell not found"
}

run_pipe_diameter_contract_audit

run_media_property_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_media_property_contract.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_media_property_contract.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_media_property_contract.ps1"
    return
  fi

  echo "media property contract audit skipped: PowerShell not found"
}

run_media_property_contract_audit

run_pipe_spec_lookup_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_pipe_spec_lookup_contract.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pipe_spec_lookup_contract.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pipe_spec_lookup_contract.ps1"
    return
  fi

  echo "pipe specification contract audit skipped: PowerShell not found"
}

run_pipe_spec_lookup_contract_audit

run_gas_density_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_gas_density_contract.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_gas_density_contract.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_gas_density_contract.ps1"
    return
  fi

  echo "gas density contract audit skipped: PowerShell not found"
}

run_gas_density_contract_audit

run_solution_preparation_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_solution_preparation_contract.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_solution_preparation_contract.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_solution_preparation_contract.ps1"
    return
  fi

  echo "solution preparation contract audit skipped: PowerShell not found"
}

run_solution_preparation_contract_audit

run_ph_calculator_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_ph_calculator_contract.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_ph_calculator_contract.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_ph_calculator_contract.ps1"
    return
  fi

  echo "pH calculator contract audit skipped: PowerShell not found"
}

run_ph_calculator_contract_audit

run_standard_dn_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_standard_dn_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_standard_dn_contract.ps1"
    return
  fi
  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_standard_dn_contract.ps1"
    return
  fi
  echo "standard DN contract audit skipped: PowerShell not found"
}

run_standard_dn_contract_audit

run_reynolds_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_reynolds_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_reynolds_contract.ps1"
    return
  fi
  echo "Reynolds contract audit skipped: PowerShell not found"
}

run_reynolds_contract_audit

run_velocity_reference_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_velocity_reference_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_velocity_reference_contract.ps1"
    return
  fi
  echo "velocity reference contract audit skipped: PowerShell not found"
}

run_velocity_reference_contract_audit

run_pipe_pressure_drop_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_pipe_pressure_drop_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pipe_pressure_drop_contract.ps1"
    return
  fi
  echo "pipe pressure drop contract audit skipped: PowerShell not found"
}

run_pipe_pressure_drop_contract_audit

run_fitting_resistance_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_fitting_resistance_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_fitting_resistance_contract.ps1"
    return
  fi
  echo "fitting resistance contract audit skipped: PowerShell not found"
}

run_fitting_resistance_contract_audit

run_gravity_flow_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_gravity_flow_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_gravity_flow_contract.ps1"
    return
  fi
  echo "gravity flow contract audit skipped: PowerShell not found"
}

run_gravity_flow_contract_audit

run_hydraulic_gradient_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_hydraulic_gradient_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_hydraulic_gradient_contract.ps1"
    return
  fi
  echo "hydraulic gradient contract audit skipped: PowerShell not found"
}

run_hydraulic_gradient_contract_audit

run_pipe_wall_thickness_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_pipe_wall_thickness_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pipe_wall_thickness_contract.ps1"
    return
  fi
  echo "pipe wall thickness contract audit skipped: PowerShell not found"
}

run_pipe_wall_thickness_contract_audit

run_pipe_series_parallel_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_pipe_series_parallel_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pipe_series_parallel_contract.ps1"
    return
  fi
  echo "pipe series/parallel contract audit skipped: PowerShell not found"
}

run_pipe_series_parallel_contract_audit

run_water_hammer_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_water_hammer_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_water_hammer_contract.ps1"
    return
  fi
  echo "water hammer contract audit skipped: PowerShell not found"
}

run_water_hammer_contract_audit

run_pump_power_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_pump_power_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pump_power_contract.ps1"
    return
  fi
  echo "pump power contract audit skipped: PowerShell not found"
}

run_pump_power_contract_audit

run_pump_head_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_pump_head_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pump_head_contract.ps1"
    return
  fi
  echo "pump head contract audit skipped: PowerShell not found"
}

run_pump_head_contract_audit

run_head_pressure_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_head_pressure_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_head_pressure_contract.ps1"
    return
  fi
  echo "head-pressure contract audit skipped: PowerShell not found"
}

run_head_pressure_contract_audit

run_npsha_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_npsha_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_npsha_contract.ps1"
    return
  fi
  echo "npsha contract audit skipped: PowerShell not found"
}

run_npsha_contract_audit

run_pump_affinity_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_pump_affinity_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pump_affinity_contract.ps1"
    return
  fi
  echo "pump-affinity contract audit skipped: PowerShell not found"
}

run_pump_affinity_contract_audit

run_fan_power_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_fan_power_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_fan_power_contract.ps1"
    return
  fi
  echo "fan-power contract audit skipped: PowerShell not found"
}

run_fan_power_contract_audit

run_npsh_margin_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_npsh_margin_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_npsh_margin_contract.ps1"
    return
  fi
  echo "npsh-margin contract audit skipped: PowerShell not found"
}

run_npsh_margin_contract_audit

run_vertical_tank_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_vertical_tank_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_vertical_tank_contract.ps1"
    return
  fi
  echo "vertical-tank contract audit skipped: PowerShell not found"
}

run_vertical_tank_contract_audit

run_horizontal_tank_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_horizontal_tank_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_horizontal_tank_contract.ps1"
    return
  fi
  echo "horizontal-tank contract audit skipped: PowerShell not found"
}

run_horizontal_tank_contract_audit

run_spherical_tank_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_spherical_tank_contract.ps1"
    return
  fi
  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_spherical_tank_contract.ps1"
    return
  fi
  echo "spherical-tank contract audit skipped: PowerShell not found"
}

run_spherical_tank_contract_audit

run_rectangular_tank_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_rectangular_tank_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_rectangular_tank_contract.ps1"; return; fi
  echo "rectangular-tank contract audit skipped: PowerShell not found"
}

run_rectangular_tank_contract_audit

run_tank_wall_thickness_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_tank_wall_thickness_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_tank_wall_thickness_contract.ps1"; return; fi
  echo "tank-wall-thickness contract audit skipped: PowerShell not found"
}

run_tank_wall_thickness_contract_audit

run_control_valve_cv_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_control_valve_cv_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_control_valve_cv_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_control_valve_cv_contract.ps1"; return; fi
  echo "control-valve-cv contract audit skipped: PowerShell not found"
}

run_control_valve_cv_contract_audit

run_choked_flow_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_choked_flow_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_choked_flow_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_choked_flow_contract.ps1"; return; fi
  echo "choked-flow contract audit skipped: PowerShell not found"
}

run_choked_flow_contract_audit

run_orifice_meter_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_orifice_meter_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_orifice_meter_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_orifice_meter_contract.ps1"; return; fi
  echo "orifice-meter contract audit skipped: PowerShell not found"
}

run_orifice_meter_contract_audit

run_safety_valve_relief_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_safety_valve_relief_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_safety_valve_relief_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_safety_valve_relief_contract.ps1"; return; fi
  echo "safety-valve-relief contract audit skipped: PowerShell not found"
}

run_safety_valve_relief_contract_audit

run_prv_sizing_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_prv_sizing_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_prv_sizing_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_prv_sizing_contract.ps1"; return; fi
  echo "prv-sizing contract audit skipped: PowerShell not found"
}

run_prv_sizing_contract_audit

run_heat_conduction_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_heat_conduction_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_heat_conduction_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_heat_conduction_contract.ps1"; return; fi
  echo "heat-conduction contract audit skipped: PowerShell not found"
}

run_heat_conduction_contract_audit

run_pipe_thermal_expansion_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_pipe_thermal_expansion_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pipe_thermal_expansion_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pipe_thermal_expansion_contract.ps1"; return; fi
  echo "pipe-thermal-expansion contract audit skipped: PowerShell not found"
}

run_pipe_thermal_expansion_contract_audit

run_gas_reducer_pressure_drop_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_gas_reducer_pressure_drop_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_gas_reducer_pressure_drop_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_gas_reducer_pressure_drop_contract.ps1"; return; fi
  echo "gas-reducer-pressure-drop contract audit skipped: PowerShell not found"
}

run_gas_reducer_pressure_drop_contract_audit

run_humid_air_properties_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_humid_air_properties_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_humid_air_properties_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_humid_air_properties_contract.ps1"; return; fi
  echo "humid-air-properties contract audit skipped: PowerShell not found"
}

run_humid_air_properties_contract_audit

run_three_phase_power_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_three_phase_power_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_three_phase_power_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_three_phase_power_contract.ps1"; return; fi
  echo "three-phase-power contract audit skipped: PowerShell not found"
}

run_three_phase_power_contract_audit

run_pump_system_curve_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_pump_system_curve_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pump_system_curve_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_pump_system_curve_contract.ps1"; return; fi
  echo "pump-system-curve contract audit skipped: PowerShell not found"
}

run_pump_system_curve_contract_audit

run_compressed_air_receiver_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_compressed_air_receiver_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_compressed_air_receiver_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_compressed_air_receiver_contract.ps1"; return; fi
  echo "compressed-air-receiver contract audit skipped: PowerShell not found"
}

run_compressed_air_receiver_contract_audit

run_convection_ht_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then windows_root="$(wslpath -w "$ROOT")"; fi
  if command -v cygpath >/dev/null 2>&1; then windows_root="$(cygpath -w "$ROOT")"; fi
  if command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\scripts\ai\audit_convection_ht_contract.ps1"; return; fi
  if command -v powershell >/dev/null 2>&1; then powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_convection_ht_contract.ps1"; return; fi
  if command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_convection_ht_contract.ps1"; return; fi
  echo "convection-ht contract audit skipped: PowerShell not found"
}

run_convection_ht_contract_audit

run_unified_tool_contract_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_tool_contracts_unified.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_tool_contracts_unified.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_tool_contracts_unified.ps1"
    return
  fi

  echo "unified tool contract audit skipped: PowerShell not found"
}

run_unified_tool_contract_audit

run_tool_header_style_audit() {
  local windows_root="$ROOT"
  if command -v wslpath >/dev/null 2>&1; then
    windows_root="$(wslpath -w "$ROOT")"
  elif command -v cygpath >/dev/null 2>&1; then
    windows_root="$(cygpath -w "$ROOT")"
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$windows_root\\scripts\\ai\\audit_tool_header_styles.ps1"
    return
  fi

  if command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_tool_header_styles.ps1"
    return
  fi

  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$ROOT/scripts/ai/audit_tool_header_styles.ps1"
    return
  fi

  echo "tool header style audit skipped: PowerShell not found"
}

run_tool_header_style_audit

run_harmony_build() {
  local args=(--no-daemon --mode module -p module=entry assembleHap)

  if command -v powershell.exe >/dev/null 2>&1; then
    local windows_root="$ROOT"
    if command -v wslpath >/dev/null 2>&1; then
      windows_root="$(wslpath -w "$ROOT")"
    elif command -v cygpath >/dev/null 2>&1; then
      windows_root="$(cygpath -w "$ROOT")"
    fi

    if powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "if ((Test-Path -LiteralPath 'C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe') -and (Test-Path -LiteralPath 'C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js')) { exit 0 } else { exit 1 }"; then
      echo "DevEco Studio 6.1 Hvigor detected; running HarmonyOS API 23 build checks"
      powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "\$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'; \$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'; \$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'; \$env:PATH='C:\Program Files\Huawei\DevEco Studio\jbr\bin;' + \$env:PATH; Set-Location -LiteralPath '${windows_root:-$ROOT}'; & \$node \$hvigor --no-daemon --mode module -p product=default assembleHap --analyze=normal --parallel --incremental; exit \$LASTEXITCODE"
      return
    fi
  fi

  if [[ -f "./hvigorw.bat" ]] && command -v powershell.exe >/dev/null 2>&1; then
    local windows_root="$ROOT"
    if command -v wslpath >/dev/null 2>&1; then
      windows_root="$(wslpath -w "$ROOT")"
    elif command -v cygpath >/dev/null 2>&1; then
      windows_root="$(cygpath -w "$ROOT")"
    fi
    echo "hvigor wrapper detected; running HarmonyOS build checks with Windows wrapper"
    powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "\$env:NODE_HOME='C:\Users\13818\.codex\vendor_imports\node18-hvigor\node_modules\node\bin'; \$env:PATH='C:\Program Files (x86)\Huawei\DevEco Studio\jbr\bin;' + \$env:PATH; Set-Location -LiteralPath '${windows_root:-$ROOT}'; & .\hvigorw.bat ${args[*]}; exit \$LASTEXITCODE"
    return
  fi

  if [[ -x "./hvigorw" ]]; then
    echo "hvigor wrapper detected; running HarmonyOS build checks"
    NODE_HOME="/c/Users/13818/.codex/vendor_imports/node18-hvigor/node_modules/node/bin" \
      PATH="/c/Program Files (x86)/Huawei/DevEco Studio/jbr/bin:$PATH" \
      ./hvigorw "${args[@]}"
    return
  fi

  if command -v hvigor >/dev/null 2>&1; then
    echo "hvigor detected; running HarmonyOS build checks"
    hvigor "${args[@]}"
    return
  fi

  echo "SDK missing: hvigor not found; skipped HarmonyOS build/test"
}

run_harmony_build

run_harmony_tests() {
  if command -v powershell.exe >/dev/null 2>&1; then
    local windows_root="$ROOT"
    if command -v wslpath >/dev/null 2>&1; then
      windows_root="$(wslpath -w "$ROOT")"
    elif command -v cygpath >/dev/null 2>&1; then
      windows_root="$(cygpath -w "$ROOT")"
    fi

    if powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "if ((Test-Path -LiteralPath 'C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe') -and (Test-Path -LiteralPath 'C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js')) { exit 0 } else { exit 1 }"; then
      echo "DevEco Studio 6.1 Hvigor detected; running ArkTS domain regression suite"
      powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "\$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'; \$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'; \$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'; \$env:PATH='C:\Program Files\Huawei\DevEco Studio\jbr\bin;' + \$env:PATH; Set-Location -LiteralPath '${windows_root:-$ROOT}'; \$started=[datetime]::UtcNow; & \$node \$hvigor --no-daemon --mode module -p module=entry -p product=default test --analyze=normal --parallel --incremental; \$testExit=\$LASTEXITCODE; if (\$testExit -ne 0) { exit \$testExit }; & powershell.exe -NoProfile -ExecutionPolicy Bypass -File '${windows_root:-$ROOT}\\scripts\\ai\\verify_hypium_results.ps1' -NotBeforeUtc \$started; exit \$LASTEXITCODE"
      return
    fi
  fi

  echo "SDK missing: skipped ArkTS domain regression suite"
}

run_harmony_tests
