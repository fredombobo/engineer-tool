export interface SelectOption {
  value: string;
  icon: string;
}

export function selectOption(value: string): SelectOption {
  return {
    value,
    icon: ''
  };
}
