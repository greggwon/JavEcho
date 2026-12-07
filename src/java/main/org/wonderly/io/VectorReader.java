package org.wonderly.io;

import java.util.*;
import java.io.*;
import org.wonderly.util.*;

public class VectorReader<T> {	
	public @SuppressWarnings("unchecked") Vector<T> read(ObjectInputStream is) 
			throws IOException, ClassNotFoundException {
		Object obj = is.readObject();
		// Lists may have been saved as some other List type, such as ArrayList.
		if( obj instanceof Collection && !(obj instanceof Vector) )
			return new Vector<T>( (Collection<T>)obj );
		return (Vector<T>)obj;		
	}
}