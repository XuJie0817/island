package com.oasisfeng.island.util;

import androidx.test.ext.junit.runners.AndroidJUnit4;

import org.junit.Test;
import org.junit.runner.RunWith;

import static org.junit.Assert.assertNotNull;

@RunWith(AndroidJUnit4.class)
public class HacksInitializationTest {

@Test public void hacksClassInitializes() throws Exception {
final Class<?> hacks = Class.forName("com.oasisfeng.island.util.Hacks", true, getClass().getClassLoader());
assertNotNull(hacks);
}
}
