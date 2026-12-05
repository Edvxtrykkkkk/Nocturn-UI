import { nocturnNotify } from './notify';
import { NocturnTheme } from './theme';
import type { CustomItem, NocturnTab } from './types';

export function createInitialTabs(handlers: {
  onDestroyWindow: () => void;
}): NocturnTab[] {
  return [
    {
      name: 'Document',
      icon: 'component',
      sections: [
        {
          id: 'overview',
          title: 'Overview',
          items: [
            {
              id: 'overview-header',
              name: 'Overview Header',
              type: 'Header',
              text: 'Nocturn UI Elements',
              visible: true,
            },
            {
              id: 'overview-info',
              name: 'Overview Info',
              type: 'Paragraph',
              title: 'Component Documentation',
              text: 'Complete showcase of Nocturn UI elements organized cleanly inside one Document tab.',
              textWrapped: true,
              visible: true,
            },
            {
              id: 'overview-divider',
              name: 'Overview Divider',
              type: 'Divider',
              visible: true,
            },
            {
              id: 'custom-row',
              name: 'Custom Row',
              type: 'Custom',
              height: 46,
              visible: true,
              children: [
                {
                  type: 'Icon',
                  icon: 'globe',
                  x: 14,
                  y: 16,
                  width: 14,
                  height: 14,
                  color: NocturnTheme.TextDim,
                  transparency: 0.1,
                },
                {
                  type: 'TextLabel',
                  text: 'Custom Container',
                  x: 36,
                  y: 8,
                  width: 260,
                  height: 14,
                  font: 'Medium',
                  textSize: 12,
                  color: NocturnTheme.Text,
                },
                {
                  type: 'TextLabel',
                  text: 'Built with Children and Build(container)',
                  x: 36,
                  y: 23,
                  width: 290,
                  height: 14,
                  font: 'Regular',
                  textSize: 10,
                  color: NocturnTheme.TextDim,
                  transparency: 0.45,
                },
              ],
              rightBadge: 'v0.1 Beta',
            },
          ],
        },
        {
          id: 'interactive-controls',
          title: 'Interactive Controls',
          items: [
            {
              id: 'toggle-off',
              name: 'Toggle (Default Off)',
              type: 'Toggle',
              description: 'Enable or disable boolean state',
              value: false,
              visible: true,
              onChange: (state) => {
                nocturnNotify.notify({
                  Title: 'Toggle (Default Off)',
                  Desc: `State changed to ${state}`,
                  Type: state ? 'Success' : 'Info',
                  Duration: 3,
                });
              },
            },
            {
              id: 'toggle-on',
              name: 'Toggle (Default On)',
              type: 'Toggle',
              description: 'Pre-enabled toggle example',
              value: true,
              visible: true,
              onChange: (state) => {
                nocturnNotify.notify({
                  Title: 'Toggle (Default On)',
                  Desc: `State changed to ${state}`,
                  Type: state ? 'Success' : 'Warn',
                  Duration: 3,
                });
              },
            },
            {
              id: 'circular-checkbox',
              name: 'Circular Checkbox',
              type: 'Checkbox',
              description: 'Toggle circular selection state',
              value: true,
              visible: true,
              onChange: (state) => {
                nocturnNotify.notify({
                  Title: 'Circular Checkbox',
                  Desc: `Checked: ${state}`,
                  Type: 'Info',
                  Duration: 3,
                });
              },
            },
            {
              id: 'integer-slider',
              name: 'Integer Slider',
              type: 'Slider',
              description: 'Adjust whole number value (0 - 100)',
              min: 0,
              max: 100,
              increment: 1,
              value: 50,
              visible: true,
            },
            {
              id: 'decimal-slider',
              name: 'Decimal Slider',
              type: 'Slider',
              description: 'Adjust precision multiplier (0.5 - 5.0)',
              min: 0.5,
              max: 5.0,
              increment: 0.25,
              value: 1.5,
              visible: true,
            },
            {
              id: 'input-box',
              name: 'Input Box',
              type: 'Input',
              description: 'Enter custom text value',
              placeholder: 'Type value...',
              value: '',
              visible: true,
              onChange: (val, enterPressed) => {
                if (enterPressed && val.trim()) {
                  nocturnNotify.notify({
                    Title: 'Input Submitted',
                    Desc: val,
                    Type: 'Success',
                    Duration: 3.5,
                  });
                }
              },
            },
            {
              id: 'button',
              name: 'Button',
              type: 'Button',
              description: 'Run immediate action once',
              visible: true,
              onClick: () => {
                nocturnNotify.notify({
                  Title: 'Action Executed',
                  Desc: 'Button callback invoked',
                  Type: 'Info',
                  Duration: 3.5,
                });
              },
            },
          ],
        },
        {
          id: 'selection-lists',
          title: 'Selection & Lists',
          items: [
            {
              id: 'dropdown-single',
              name: 'Dropdown (Single Select)',
              type: 'Dropdown',
              description: 'Select 1 option with internal search',
              options: ['Standard', 'Fast', 'Stealth', 'Turbo', 'Balanced'],
              value: 'Standard',
              visible: true,
              onChange: (val) => {
                nocturnNotify.notify({
                  Title: 'Dropdown Selected',
                  Desc: `Mode set to ${val}`,
                  Type: 'Info',
                  Duration: 3,
                });
              },
            },
            {
              id: 'dropdown-multi',
              name: 'Multi Dropdown (Multi Select)',
              type: 'MultiDropdown',
              description: 'Select multiple options with search',
              options: ['Player', 'Visual', 'Combat', 'Utility', 'World'],
              value: ['Player', 'Visual'],
              visible: true,
            },
            {
              id: 'searchable-list',
              name: 'Searchable List',
              type: 'List',
              items: ['Alpha', 'Beta', 'Gamma', 'Delta', 'Epsilon'],
              value: 'Alpha',
              searchable: true,
              height: 136,
              visible: true,
            },
          ],
        },
        {
          id: 'notifications',
          title: 'Notifications (SetNotify)',
          items: [
            {
              id: 'notify-info',
              name: 'Notify Info',
              type: 'Button',
              description: 'Trigger Info notification toast',
              visible: true,
              onClick: () => {
                nocturnNotify.notify({
                  Title: 'Notification Title',
                  Desc: 'Notification Description',
                  Type: 'Info',
                  Duration: 5,
                });
              },
            },
            {
              id: 'notify-success',
              name: 'Notify Success',
              type: 'Button',
              description: 'Trigger Success notification toast',
              visible: true,
              onClick: () => {
                nocturnNotify.notify({
                  Title: 'Success',
                  Desc: 'Connected via SetNotify & Notify',
                  Type: 'Success',
                  Duration: 4,
                });
              },
            },
            {
              id: 'notify-warn',
              name: 'Notify Warn',
              type: 'Button',
              description: 'Trigger Warning notification toast',
              visible: true,
              onClick: () => {
                nocturnNotify.notify({
                  Title: 'Warning',
                  Desc: 'Check your configuration settings',
                  Type: 'Warn',
                  Duration: 4,
                });
              },
            },
            {
              id: 'notify-error',
              name: 'Notify Error',
              type: 'Button',
              description: 'Trigger Error notification toast',
              visible: true,
              onClick: () => {
                nocturnNotify.notify({
                  Title: 'Error',
                  Desc: 'Action failed or cancelled',
                  Type: 'Error',
                  Duration: 4,
                });
              },
            },
          ],
        },
        {
          id: 'system',
          title: 'System',
          items: [
            {
              id: 'destroy-gui',
              name: 'Destroy Gui',
              type: 'Button',
              description: 'Close and remove Nocturn UI completely',
              visible: true,
              onClick: () => {
                handlers.onDestroyWindow();
              },
            },
          ],
        },
      ],
    },
  ];
}

export const INITIAL_HOME_CUSTOM_ITEMS: CustomItem[] = [];
