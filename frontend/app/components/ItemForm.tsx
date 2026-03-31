'use client';

import { FormEvent, useState } from 'react';
import { createItem } from '@/lib/api';
import { isValidTitle } from '@/lib/utils';

interface ItemFormProps {
  onItemCreated: () => void;
}

export default function ItemForm({ onItemCreated }: ItemFormProps) {
  const [title, setTitle] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    
    if (!isValidTitle(title)) {
      setError('Please enter a valid title (1-255 characters)');
      return;
    }

    setLoading(true);
    setError('');
    try {
      await createItem(title);
      setTitle('');
      onItemCreated();
    } catch (err) {
      setError('Failed to create item');
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  return (
    <form onSubmit={handleSubmit} className="mb-8">
      <div className="flex gap-2">
        <input
          type="text"
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          placeholder="Enter a new item..."
          className="flex-1 px-4 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
          disabled={loading}
        />
        <button
          type="submit"
          disabled={loading}
          className="px-6 py-2 bg-blue-500 text-white rounded-md hover:bg-blue-600 disabled:opacity-50"
        >
          {loading ? 'Creating...' : 'Add Item'}
        </button>
      </div>
      {error && <p className="text-red-500 text-sm mt-2">{error}</p>}
    </form>
  );
}
