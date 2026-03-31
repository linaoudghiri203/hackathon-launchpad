'use client';

import { useEffect, useState } from 'react';
import ItemForm from './components/ItemForm';
import ItemList from './components/ItemList';
import { getItems } from '@/lib/api';
import { Item } from '@/lib/types';

export default function Home() {
  const [items, setItems] = useState<Item[]>([]);
  const [loading, setLoading] = useState(true);

  const fetchItems = async () => {
    setLoading(true);
    try {
      const data = await getItems();
      setItems(data);
    } catch (err) {
      console.error('Failed to fetch items:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchItems();
  }, []);

  return (
    <main className="min-h-screen bg-gradient-to-br from-blue-50 to-blue-100">
      <div className="max-w-2xl mx-auto px-4 py-16">
        <div className="bg-white rounded-lg shadow-lg p-8">
          <h1 className="text-4xl font-bold text-gray-900 mb-2">Item Manager</h1>
          <p className="text-gray-600 mb-8">A simple full-stack starter to get you building fast</p>
          
          <ItemForm onItemCreated={fetchItems} />
          <div className="border-t pt-8">
            <h2 className="text-xl font-semibold text-gray-900 mb-4">Items</h2>
            <ItemList items={items} loading={loading} />
          </div>
        </div>
      </div>
    </main>
  );
}
