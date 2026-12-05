export type NocturnComponentType =
  | 'Toggle'
  | 'Button'
  | 'Input'
  | 'Slider'
  | 'Checkbox'
  | 'Dropdown'
  | 'MultiDropdown'
  | 'List'
  | 'Custom'
  | 'Divider'
  | 'Header'
  | 'Paragraph';

export interface BaseComponentItem {
  id: string;
  name: string;
  type: NocturnComponentType;
  visible: boolean;
}

export interface ToggleItem extends BaseComponentItem {
  type: 'Toggle';
  description?: string;
  value: boolean;
  onChange?: (state: boolean) => void;
}

export interface ButtonItem extends BaseComponentItem {
  type: 'Button';
  description?: string;
  onClick?: () => void;
}

export interface InputItem extends BaseComponentItem {
  type: 'Input';
  description?: string;
  placeholder?: string;
  value: string;
  onChange?: (value: string, enterPressed: boolean) => void;
}

export interface SliderItem extends BaseComponentItem {
  type: 'Slider';
  description?: string;
  min: number;
  max: number;
  increment: number;
  value: number;
  onChange?: (value: number) => void;
}

export interface CheckboxItem extends BaseComponentItem {
  type: 'Checkbox';
  description?: string;
  value: boolean;
  onChange?: (state: boolean) => void;
}

export interface DropdownItem extends BaseComponentItem {
  type: 'Dropdown';
  description?: string;
  options: string[];
  value: string | null;
  onChange?: (value: string) => void;
}

export interface MultiDropdownItem extends BaseComponentItem {
  type: 'MultiDropdown';
  description?: string;
  options: string[];
  value: string[];
  onChange?: (values: string[]) => void;
}

export interface ListItem extends BaseComponentItem {
  type: 'List';
  items: string[];
  value: string | null;
  searchable: boolean;
  height: number;
  onChange?: (value: string) => void;
}

export interface CustomChildText {
  type: 'TextLabel';
  text: string;
  x: number;
  y: number;
  width: number;
  height: number;
  font?: 'Regular' | 'Medium';
  textSize?: number;
  color?: string;
  transparency?: number;
}

export interface CustomChildIcon {
  type: 'Icon';
  icon: string;
  x: number;
  y: number;
  width: number;
  height: number;
  color?: string;
  transparency?: number;
}

export type CustomChild = CustomChildText | CustomChildIcon;

export interface CustomItem extends BaseComponentItem {
  type: 'Custom';
  height: number;
  children?: CustomChild[];
  rightBadge?: string;
}

export interface DividerItem extends BaseComponentItem {
  type: 'Divider';
}

export interface HeaderItem extends BaseComponentItem {
  type: 'Header';
  text: string;
  color?: string;
  textSize?: number;
}

export interface ParagraphItem extends BaseComponentItem {
  type: 'Paragraph';
  title?: string;
  text: string;
  textWrapped?: boolean;
  textSize?: number;
  color?: string;
  height?: number;
}

export type NocturnItem =
  | ToggleItem
  | ButtonItem
  | InputItem
  | SliderItem
  | CheckboxItem
  | DropdownItem
  | MultiDropdownItem
  | ListItem
  | CustomItem
  | DividerItem
  | HeaderItem
  | ParagraphItem;

export interface NocturnSection {
  id: string;
  title?: string;
  items: NocturnItem[];
}

export interface NocturnTab {
  name: string;
  icon?: string;
  sections: NocturnSection[];
}

export type NotifyType = 'Info' | 'Success' | 'Warn' | 'Error';

export interface NotifyConfig {
  Title?: string;
  Desc?: string;
  Description?: string;
  Type?: NotifyType;
  Duration?: number;
  Icon?: string;
}

export interface ActiveNotification {
  id: string;
  title: string;
  desc: string;
  type: NotifyType;
  duration: number;
  icon?: string;
  closing: boolean;
  forcedClose: boolean;
}
