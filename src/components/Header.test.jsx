import React from 'react';
import { render, screen } from '@testing-library/react';
import Header from './Header';
import { expect, test } from 'vitest';

test('renders header with title and button', () => {
  render(<Header />);
  const titleElement = screen.getByText(/Sales Dashboard/i);
  const buttonElement = screen.getByText(/Upload CSV/i);
  expect(titleElement).toBeInTheDocument();
  expect(buttonElement).toBeInTheDocument();
});
