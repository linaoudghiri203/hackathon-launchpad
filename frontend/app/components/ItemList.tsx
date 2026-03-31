'use client';

import { Item } from '@/lib/types';
import { formatDate } from '@/lib/utils';

interface ItemListProps {
  items: Item[];
  loading: boolean;
}

export default function ItemList({ items, loading }: ItemListProps) {
  if (loading) {
    return <p className="text-gray-500">Loading items...</p>;
  }

  if (items.length === 0) {
    return <p className="text-gray-500">No items yet. Create one to get started!</p>;
  }

  return (
    <div className="space-y-2">
      {items.map((item) => (
        <div
          key={item.id}
          className="p-4 border border-gray-200 rounded-md hover:bg-gray-50"
        >
          <h3 className="font-medium text-gray-900">{item.title}</h3>
          <p className="text-sm text-gray-500">
            {formatDate(item.created_at)}
          </p>
        </div>
      ))}
    </div>
  );
}
